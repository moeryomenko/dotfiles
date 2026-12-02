function __klogs_label_selector_pending
    set -l current_token (commandline -ct)
    if string match -q -- '-*' "$current_token"
        return 1
    end

    set -l tokens (commandline -opc)
    set -e tokens[1]
    set -l expects_value 0

    for token in $tokens
        if test $expects_value -eq 1
            set expects_value 0
            continue
        end

        switch $token
            case --context -n --namespace
                set expects_value 1
            case -f
            case '-*'
            case '*'
                return 1
        end
    end

    test $expects_value -eq 0
end

complete -c klogs -f -s f -d 'Follow logs'
complete -c klogs -f -l context -r -d 'Kubernetes context'
complete -c klogs -f -s n -l namespace -r -d 'Kubernetes namespace'
complete -c klogs -f -n __klogs_label_selector_pending -a '(__k8s_select_label)' -d 'Select label selector'
