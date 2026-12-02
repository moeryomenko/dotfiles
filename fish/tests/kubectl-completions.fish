#!/usr/bin/env fish

# Run with: fish fish/tests/kubectl-completions.fish
set -l fish_config (path resolve (status dirname)/../.config/fish)
set -g fish_function_path $fish_config/functions $fish_function_path
set -g fish_complete_path $fish_config/completions $fish_complete_path
set -g picker_log (mktemp)
or exit 1

function cleanup --on-event fish_exit
    rm -f -- $picker_log
end

function kubectl
    if contains -- get $argv; and contains -- pods $argv; and contains -- json $argv
        printf '%s\n' '{"items":[{"metadata":{"labels":{"app":"web"}}}]}'
    else
        command kubectl $argv
    end
end

function fzf
    echo called >>$picker_log
    cat >/dev/null
    echo app=web
end

set -l commands (complete -C 'kubectl g')
if not string match -rq '^get(\t|$)' -- $commands
    echo 'FAIL: kubectl subcommand completion is missing' >&2
    exit 1
end
if test -s $picker_log
    echo 'FAIL: label picker ran during subcommand completion' >&2
    exit 1
end

set -l labels (complete -C 'kubectl get pods -l ')
if not contains -- 'app=web	Pod label selector' $labels
    echo 'FAIL: selector completion is missing' >&2
    exit 1
end
if not test -s $picker_log
    echo 'FAIL: label picker did not run' >&2
    exit 1
end

echo 'PASS: kubectl commands and label selectors complete'
