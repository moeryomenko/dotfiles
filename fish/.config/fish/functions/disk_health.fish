function disk_health --description "Show SMART wear, writes and errors for all local disks"
    if not command -sq smartctl
        echo "disk_health: smartctl not found (install smartmontools)" >&2
        return 127
    end

    set -l root_cmd
    if test (id -u) -ne 0
        if not command -sq sudo
            echo "disk_health: root privileges required, sudo not found" >&2
            return 1
        end
        set root_cmd sudo
    end

    set -l printed 0

    for line in (lsblk -dn -P -o NAME,TYPE,ROTA,SIZE,MODEL)
        set -l fields (string match -r '^NAME="([^"]*)" TYPE="([^"]*)" ROTA="([^"]*)" SIZE="([^"]*)" MODEL="([^"]*)"$' -- $line)
        test (count $fields) -eq 6; or continue

        set -l name $fields[2]
        set -l type $fields[3]
        set -l rota $fields[4]
        set -l size $fields[5]
        set -l model (string trim -- $fields[6])

        test "$type" = disk; or continue
        string match -qr '^(zram|loop|sr)' -- $name; and continue

        set -l kind SSD
        set -l color green
        if test "$rota" = 1
            set kind HDD
            set color cyan
        end

        test -n "$model"; or set model $name

        if test $printed -gt 0
            echo
        end
        set printed (math $printed + 1)

        set_color --bold $color
        printf '%s' $model
        set_color normal
        printf ' [%s %s]\n' $size $kind

        set -l attrs ($root_cmd smartctl -A /dev/$name 2>/dev/null)
        if not string match -qr 'SMART/Health Information|ATTRIBUTE_NAME' -- $attrs
            set_color brblack
            echo "  SMART data unavailable"
            set_color normal
            continue
        end

        printf '%s\n' $attrs | awk '
            function field(line,    v) {
                v = line
                sub(/^[^:]+:[ \t]*/, "", v)
                sub(/[ \t]+$/, "", v)
                return v
            }
            /^SMART\/Health Information/ { nvme = 1 }
            /^Percentage Used:/ { used = field($0) }
            /^Available Spare:/ { spare = field($0) }
            /^Available Spare Threshold:/ { threshold = field($0) }
            /^Data Units Written:/ { written = field($0) }
            /^Media and Data Integrity Errors:/ { media = field($0) }
            /^Temperature:/ { temp = field($0) }
            /^ *5 +Reallocated_Sector_Ct/ { realloc = $NF }
            /^ *194 +Temperature_Celsius/ {
                line = $0
                sub(/.*[ \t]-[ \t]+/, "", line)
                split(line, parts, /[ \t(]+/)
                atemp = parts[1]
            }
            /^ *231 +SSD_Life_Left/ { life = $NF }
            /^ *233 +Media_Wearout_Indicator/ { life = $NF }
            /^ *241 +Total_LBAs_Written/ { lba = $NF }
            END {
                if (nvme) {
                    printf "Percentage used\t%s\n", (used == "" ? "-" : used)
                    if (spare != "" && threshold != "")
                        printf "Available spare\t%s (threshold %s)\n", spare, threshold
                    else
                        printf "Available spare\t%s\n", (spare == "" ? "-" : spare)
                    printf "Data written\t%s\n", (written == "" ? "-" : written)
                    printf "Media errors\t%s\n", (media == "" ? "-" : media)
                    if (temp != "")
                        printf "Temperature\t%s\n", temp
                    exit
                }
                if (life ~ /^[0-9]+$/)
                    printf "Percentage used\t%d%%\n", 100 - life
                else
                    printf "Percentage used\t-\n"
                if (lba ~ /^[0-9]+$/)
                    printf "Data written\t%.2f TB\n", lba * 512 / 1000000000000
                else
                    printf "Data written\t-\n"
                printf "Reallocated sectors\t%s\n", (realloc == "" ? "-" : realloc)
                if (atemp != "")
                    printf "Temperature\t%s C\n", atemp
            }
        ' | while read -l row
            set -l pair (string split -m 1 \t -- $row)
            printf '  %-20s %s\n' "$pair[1]:" "$pair[2]"
        end
    end

    if test $printed -eq 0
        echo "disk_health: no physical disks found" >&2
        return 1
    end
end
