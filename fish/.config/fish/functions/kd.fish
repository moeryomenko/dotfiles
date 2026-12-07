function kd
    argparse n/namespace= context= -- $argv
    or begin
        echo "Usage: kd [--context CONTEXT] [-n NAMESPACE] [POD]" >&2
        return 2
    end

    if test (count $argv) -gt 1
        echo "Usage: kd [--context CONTEXT] [-n NAMESPACE] [POD]" >&2
        return 2
    end

    set -l pod $argv[1]
    set -l kubectl_options
    set -l selector_options
    if set -q _flag_context
        set -a kubectl_options --context "$_flag_context"
        set -a selector_options --context "$_flag_context"
    end
    if set -q _flag_n
        set -a kubectl_options -n "$_flag_n"
        set -a selector_options -n "$_flag_n"
    end

    if test -z "$pod"
        set pod (__k8s_select_pod $selector_options)
    end

    if test -z "$pod"
        return 1
    end

    kubectl $kubectl_options get po "$pod" -o yaml | bat -l yaml
end
