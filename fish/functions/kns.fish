function kns --description 'set kube namespace for this shell only'
    if not set -q argv[1]
        kubectl get ns -o name | string replace 'namespace/' ''
        return
    end
    set -q __kube_base; or set -gx __kube_base $KUBECONFIG
    if test "$argv[1]" = -
        set -e __kube_ns
    else
        set -gx __kube_ns $argv[1]
    end
    __kube_write; or __kube_reset
end
