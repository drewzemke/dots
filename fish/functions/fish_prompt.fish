function fish_prompt
    set -l segments (string split / (string replace -r "^$HOME" '~' $PWD))
    set -l last $segments[-1]
    set -e segments[-1]

    set -l path
    for seg in $segments
        # keep the dot on hidden dirs so `.config` shortens to `.c`
        set -a path (set_color blue)(string sub -l (string match -q '.*' -- $seg; and echo 2; or echo 1) -- $seg)
    end
    set -a path (set_color -o blue)$last(set_color normal)

    # clear fish's ⏎ so zellij keeps the osc 133 prompt marker (CopyLastCommandOutput)
    echo -n \e\[K
    if test -n "$SSH_TTY"
        echo -n (set_color green)"$USER"(set_color white)'@'(set_color cyan)(prompt_hostname)' '
    end
    if test -n "$IN_NIX_SHELL"
        echo -n (set_color white)'  '
    end
    echo -n (string join (set_color blue)/ $path)' '
    if test -n "$SHELL_LABEL"
        echo -n (set_color magenta)"$SHELL_LABEL"(set_color normal)' '
    end
    echo -n (set_color red)❯(set_color yellow)❯(set_color green)❯(set_color normal)' '
end
