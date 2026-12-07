function __kube_write
    # per-shell kubeconfig listed first so its current-context and context entry win the merge
    set -l base $__kube_base
    test -n "$base"; or set base ~/.kube/config
    set -l ctx $__kube_ctx
    test -n "$ctx"; or set ctx (KUBECONFIG=$base kubectl config current-context 2>/dev/null)
    if test -z "$ctx"
        echo "no current context to use" >&2
        return 1
    end

    set -l fields (KUBECONFIG=$base kubectl config view -o jsonpath="{.contexts[?(@.name==\"$ctx\")].context.cluster}{'\n'}{.contexts[?(@.name==\"$ctx\")].context.user}{'\n'}{.contexts[?(@.name==\"$ctx\")].context.namespace}" 2>/dev/null)
    if test -z "$fields[1]"
        echo "unknown context: $ctx" >&2
        return 1
    end
    set -l ns $__kube_ns
    test -n "$ns"; or set ns $fields[3]

    set -l dir (path resolve $TMPDIR/kube)
    mkdir -p $dir; and chmod 700 $dir
    set -l file $dir/$fish_pid.yaml
    printf '%s\n' \
        'apiVersion: v1' \
        'kind: Config' \
        "current-context: \"$ctx\"" \
        'contexts:' \
        "- name: \"$ctx\"" \
        '  context:' \
        "    cluster: \"$fields[1]\"" \
        "    user: \"$fields[2]\"" \
        (test -n "$ns"; and echo "    namespace: \"$ns\"") >$file

    set -gx __kube_ctx $ctx
    set -gx __kube_shown_ns $ns
    set -gx KUBECONFIG $file:$base
end
