function kevents
    argparse n/namespace= context= -- $argv
    or begin
        echo "Usage: kevents [--context CONTEXT] [-n NAMESPACE]" >&2
        return 2
    end

    if test (count $argv) -gt 1
        echo "Usage: kevents [--context CONTEXT] [-n NAMESPACE] [POD]" >&2
        return 2
    end

    set -l context 2gis-production-m1
    if set -q _flag_context
        set context "$_flag_context"
    end

    set -l namespace radar
    if set -q _flag_n
        set namespace "$_flag_n"
    end

    set -l kubectl_options --context "$context" -n "$namespace"
    set -l preview_command (string join -- ' ' kubectl --context (string escape -- "$context") -n (string escape -- "$namespace") describe pod '{}')
    set -l pod $argv[1]
    if test -z "$pod"
        set pod (
            kubectl $kubectl_options get pods -o name |
                string replace 'pod/' '' |
                fzf --reverse --preview-window=right:75% \
                    --preview "$preview_command"
        )
    end

    if test -z "$pod"
        return 1
    end

    kubectl $kubectl_options get events \
        --field-selector "involvedObject.name=$pod" \
        --sort-by=.lastTimestamp
end
