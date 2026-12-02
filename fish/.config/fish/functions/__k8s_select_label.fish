function __k8s_select_label
    set -l kubectl_options
    set -l value_for
    set -l expects_value false
    set -l tokens (commandline -opc)
    set -e tokens[1]

    for token in $tokens
        if test "$expects_value" = true
            set -a kubectl_options "$value_for" "$token"
            set expects_value false
            continue
        end

        switch $token
            case --context -n --namespace
                set value_for $token
                set expects_value true
            case '-n=*'
                set -a kubectl_options -n (string replace -- '-n=' '' "$token")
            case '--namespace=*'
                set -a kubectl_options --namespace (string replace -- '--namespace=' '' "$token")
            case '--context=*'
                set -a kubectl_options --context (string replace -- '--context=' '' "$token")
            case -A --all-namespaces
                set -a kubectl_options --all-namespaces
        end
    end

    set -l query (commandline -ct)
    set query (string replace -r -- '^(--selector=|-l=)' '' "$query")

    kubectl $kubectl_options get pods -o json 2>/dev/null \
        | jq -r '.items[]?.metadata.labels // {} | to_entries[] | "\(.key)=\(.value)"' \
        | sort -u \
        | fzf --height=40% --reverse --prompt='label> ' --query "$query"
end
