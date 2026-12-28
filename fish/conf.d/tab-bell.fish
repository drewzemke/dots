status is-interactive; or return
set -q ZELLIJ_PANE_ID; and set -q ZELLIJ_SESSION_NAME; or return

# put a bell on the zellij tab when a command finishes out of view, until the next keypress here
set -g __tab_bell_file ~/.cache/tab-bells/$ZELLIJ_SESSION_NAME/$ZELLIJ_PANE_ID
mkdir -p (path dirname $__tab_bell_file)

# detach through sh so fish doesn't track the job, nohup so it outlives the pane
function __tab_bell_run
    nohup sh -c '~/dots/scripts/tab-mark "$1" >/dev/null 2>&1 &' sh $argv[1] >/dev/null 2>&1
end

function __tab_bell_clear --on-event fish_exit
    # disarm before checking for a bell, since `tab-mark bell` turns one into the other
    test -e $__tab_bell_file.armed; and command rm -f $__tab_bell_file.armed
    if test -e $__tab_bell_file.bell
        command rm -f $__tab_bell_file.bell
        __tab_bell_run sync-bells
    end
end

# copy the default bindings into a mode that clears the bell, then returns to default
function __tab_bell_bindings
    # fish prints its internal \uF5xx keys in a form that reads back as '', the catch-all
    for line in (bind -M default | string match -v '*\\uF5*')
        set -l words
        eval "set words $line"
        set -e words[1]
        set -l flags
        while string match -qr -- '^--?\w' $words[1]
            set -a flags $words[1]
            set -e words[1]
        end
        bind $flags -M tab_bell -m default -- $words[1] __tab_bell_clear $words[2..]
    end
end

function __tab_bell_arm --on-event fish_postexec
    if not set -q __tab_bell_bound
        __tab_bell_bindings
        set -g __tab_bell_bound
    end
    echo -n >$__tab_bell_file.armed
    set -g fish_bind_mode tab_bell
    __tab_bell_run bell
end

# pane ids get reused across sessions with the same name
__tab_bell_clear
