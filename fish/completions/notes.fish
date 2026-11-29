complete -c notes -f
complete -c notes -s r -l rename -d 'rename zellij tab'
complete -c notes -a '(path filter -f ~/notes/**.md | string replace ~/notes/ "")'
