function __kube_reset
    set -q __kube_base; or return 0
    rm -f (path resolve $TMPDIR/kube)/$fish_pid.yaml
    if test -n "$__kube_base"
        set -gx KUBECONFIG $__kube_base
    else
        set -e KUBECONFIG
    end
    set -e __kube_base __kube_ctx __kube_ns __kube_shown_ns
end
