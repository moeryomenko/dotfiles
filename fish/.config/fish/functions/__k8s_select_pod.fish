function __k8s_select_pod
    argparse n/namespace= context= -- $argv
    or return 2

    if test (count $argv) -ne 0
        echo "Usage: __k8s_select_pod [--context CONTEXT] [-n NAMESPACE]" >&2
        return 2
    end

    set -l kubectl_options
    if set -q _flag_context
        set -a kubectl_options --context "$_flag_context"
    end
    if set -q _flag_n
        set -a kubectl_options -n "$_flag_n"
    end

    set -l preview_options (string escape -- $kubectl_options)
    set -l preview_command (string join -- ' ' kubectl $preview_options describe po '{}')

    kubectl $kubectl_options get po -o name |
        string replace 'pod/' '' |
        fzf --reverse --preview-window=right:75% \
            --preview "$preview_command"
end
