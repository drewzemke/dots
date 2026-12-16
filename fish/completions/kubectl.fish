# omit the current token (unless it's a flag) so kubectl returns all candidates and fish can fuzzy match
kubectl completion fish \
    | string replace 'set -l lastArg (string escape -- (commandline -ct))' \
        'set -l lastArg (string escape -- "$(commandline -ct | string match -r -- "^-.*")")' \
    | string replace 'set -l prefix (commandline -t | string escape --style=regex)' \
        'set -l prefix (commandline -t | string match -r -- "^-.*" | string escape --style=regex)' \
    | source
