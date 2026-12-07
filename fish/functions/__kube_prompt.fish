function __kube_prompt
    set -q __kube_base; or return 1
    set -l out (set_color cyan)"󱃾 $__kube_ctx"
    test -n "$__kube_shown_ns"; and set -a out (set_color magenta)$__kube_shown_ns
    echo -n (string join ' ' $out)' '(set_color normal)
end
