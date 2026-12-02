kubectl completion fish | source

complete -c kubectl -f -s l -l selector -r -a '(__k8s_select_label)' -d 'Pod label selector'
