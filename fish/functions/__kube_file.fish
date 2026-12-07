function __kube_file
    # TMPDIR is unset on nixos, which would make $TMPDIR/kube an empty list
    set -l dir $XDG_RUNTIME_DIR $TMPDIR /tmp
    echo (path resolve $dir[1]/kube)/$fish_pid.yaml
end
