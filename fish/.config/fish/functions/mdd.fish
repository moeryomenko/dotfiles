function mdd --description 'View Markdown in Ghostty when tmux would drop its images'
    # Text-only modes and piped input stay in the current terminal.
    for opt in -h --help -V --version --headless --render --webp
        if contains -- $opt $argv
            command mdd $argv
            return
        end
    end
    if not isatty stdin; or contains -- - $argv
        command mdd $argv
        return
    end

    # Outside tmux the terminal can show the page itself.
    if not set -q TMUX
        command mdd $argv
        return
    end
    if not command -q ghostty
        command mdd $argv
        return
    end
    if not set -q WAYLAND_DISPLAY; and not set -q DISPLAY
        command mdd $argv
        return
    end

    set -l bin (command -s mdd)
    if test -z "$bin"
        echo "mdd: not installed" >&2
        return 127
    end

    # tmux below 3.9 drops the kitty graphics sequences mddog sends, so show
    # the page in a Ghostty window, which speaks the protocol directly.
    env -u TMUX -u TMUX_PANE ghostty --working-directory=$PWD -e $bin $argv 2>/dev/null
end
