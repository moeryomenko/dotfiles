function __kevents_pod_pending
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
            case '-*'
                return 1
            case '*'
                return 1
        end
    end

    test $expects_value -eq 0
end

function __kevents_select_pod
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
        end
    end

    __k8s_select_pod $kubectl_options
end

complete -c kevents -f -l context -r -d 'Kubernetes context'
complete -c kevents -f -s n -l namespace -r -d 'Kubernetes namespace'
complete -c kevents -f -n __kevents_pod_pending -a '(__kevents_select_pod)' -d 'Select pod'
