function kctx --description 'set kube context for this shell only'
    if not set -q argv[1]
        KUBECONFIG=$__kube_base kubectl config get-contexts -o name
        return
    end
    if test "$argv[1]" = -
        __kube_reset
        return
    end
    set -q __kube_base; or set -gx __kube_base $KUBECONFIG
    set -l prev_ctx $__kube_ctx
    set -l prev_ns $__kube_ns
    set -gx __kube_ctx $argv[1]
    # switching contexts drops a namespace picked for the old one
    test "$prev_ctx" != "$argv[1]"; and set -e __kube_ns
    __kube_write; and return

    # keep the previous state on a bad name
    if test -n "$prev_ctx"
        set -gx __kube_ctx $prev_ctx
        test -n "$prev_ns"; and set -gx __kube_ns $prev_ns
    else
        __kube_reset
    end
    return 1
end
