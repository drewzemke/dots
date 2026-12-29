# replace the command line with a suggestion based on it and what's on screen
function __ai_suggest
    set -l screen
    set -q ZELLIJ_PANE_ID; and set screen (zellij action dump-screen --pane-id $ZELLIJ_PANE_ID | string collect)

    set -l result (__ai_suggest_request "$(commandline)" "$screen" | string collect)
    if test -n "$result"
        commandline -r -- $result
        commandline -f end-of-buffer
    end
    commandline -f repaint
end
