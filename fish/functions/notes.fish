function notes
    argparse r/rename -- $argv; or return
    set orig_dir (pwd)
    cd ~/notes
    set -q _flag_rename; and zellij action rename-tab notes
    if set -q argv[1]
        $EDITOR $argv
    else
        $EDITOR ./daily/(date +%Y-%m-%d).md
    end
    cd $orig_dir
end
