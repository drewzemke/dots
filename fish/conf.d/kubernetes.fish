status is-interactive; or return

abbr -a k 'kubectl'
abbr -a K 'k9s'

function __kube_cleanup --on-event fish_exit
    rm -f (path resolve $TMPDIR/kube)/$fish_pid.yaml
end
