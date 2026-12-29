status is-interactive; or return

# detach through sh so fish doesn't track (and report on) the job
function __corner_daemon_ensure --on-event fish_prompt
    sh -c '~/dots/scripts/corner-daemon ensure >/dev/null 2>&1 &'
end

# ssh logins land in a persistent session. if zellij fails, fall through to a plain shell
# (`ssh -t <host> fish` isn't a login shell, so it skips this)
if set -q SSH_TTY; and status is-login; and not set -q ZELLIJ; and command -q zellij
    zellij attach --create main; and exec true # `exit` only leaves this file
end
