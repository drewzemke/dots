function __jj_prompt
    # skip spawning jj outside jj repos
    set -l dir $PWD
    while not test -d $dir/.jj
        test "$dir" = /; and return 1
        set dir (path dirname $dir)
    end

    # one call so the working copy is snapshotted and the repo loaded only once.
    # each commit prints its tags: w<n> (working copy, n changed files), f, o, i
    set -l tags (jj log --no-graph -r '@ | fresh() | out() | inc()' -T '
        if(current_working_copy, "w" ++ self.diff().files().len() ++ " ")
        ++ if(self.contained_in("fresh()"), "f ")
        ++ if(self.contained_in("out()"), "o ")
        ++ if(self.contained_in("inc()"), "i ")
    ' 2>/dev/null); or return
    set tags (string split -n ' ' -- $tags)

    set -l symbols
    set -l changed (string replace -rf '^w' '' -- $tags)
    if test "$changed" -gt 0
        set -a symbols (__jj_prompt_badge yellow \U000F0765 $changed)
    else
        set -a symbols (__jj_prompt_badge green \U000F0765)
    end

    set -l n (count (string match f -- $tags))
    test $n -gt 0; and set -a symbols (__jj_prompt_badge cyan \U000F04CF $n)
    set n (count (string match o -- $tags))
    test $n -gt 0; and set -a symbols (__jj_prompt_badge magenta \U000F0CE1 $n)
    set n (count (string match i -- $tags))
    test $n -gt 0; and set -a symbols (__jj_prompt_badge magenta \U000F0CDB $n)

    echo -n (string join ' ' $symbols)
end

# glyph and count in one color, spaced so the glyph renders full size
function __jj_prompt_badge -a color glyph count
    echo -n (set_color $color)(string join " " -- $glyph $count)(set_color normal)
end
