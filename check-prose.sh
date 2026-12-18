#!/bin/sh
# Prints the added prose lines in a git diff that break a mechanically checkable rule in AGENTS.md.
#
# Arguments are passed to `git diff`. Without arguments, the script checks the changes against
# `HEAD`, staged or not, and every untracked file that isn't ignored. In a repository without
# commits, it compares against the empty tree instead of `HEAD`.
#
# Prose lines are the added lines of `.md`, `.markdown`, `.txt` and `.rst` files outside fenced
# code blocks. In any other file, they are the text of comments that start a line with `//`, `#`,
# `--`, `/*` or `*`, and of `//` and `/*` comments that follow code. A line starting with `#`
# followed by `[`, `!` or a letter is skipped, because such a line is an attribute, a shebang or a
# preprocessor directive. Code spans and double-quoted text are removed before matching, so quoted
# examples don't match.
#
# Exits with status 1 if any line matches, 2 if `git diff` fails, and 0 otherwise.

set -eu

context=--unified=100000000
untracked=no

if [ "$#" -eq 0 ]; then
    untracked=yes
    if git rev-parse --verify -q HEAD >/dev/null; then
        set -- HEAD
    else
        set -- "$(git hash-object -t tree /dev/null)"
    fi
fi

# `git diff --quiet` exits with status 1 when there are changes, and with a higher status when the
# arguments are invalid. We check that here because a failure inside the pipeline below doesn't
# change the script's exit status.
status=0
git diff --quiet "$@" || status=$?
[ "$status" -le 1 ] || exit 2

# Untracked symlinks and other non-regular files are skipped.
diffs() {
    git -c core.quotePath=false diff "$context" --no-color --no-ext-diff "$@"
    if [ "$untracked" = yes ]; then
        git ls-files -z --others --exclude-standard | xargs -0 sh -c '
            context=$1
            shift
            for f; do
                if [ -f "$f" ] && [ ! -L "$f" ]; then
                    git -c core.quotePath=false diff --no-index "$context" --no-color \
                        --no-ext-diff -- /dev/null "$f" || true
                fi
            done
        ' sh "$context"
    fi
}

diffs "$@" | perl -ne '
    BEGIN { $hits = 0 }
    if (/^diff --git /) { $in_hunk = 0; $fence = 0; next }
    if (!$in_hunk) {
        # git appends a tab to names that contain a space. It quotes names that contain a quote, a
        # backslash or a control character, and escapes those characters.
        if (m{^\+\+\+ (.*?)\t?$}) {
            $file = $1;
            $file =~ s/\\(["\\])/$1/g if $file =~ s/^"(.*)"$/$1/;
            $file =~ s{^b/}{};
        }
        next unless /^@@/;
    }
    if (/^@@ -\S+ \+(\d+)/) { $line = $1; $in_hunk = 1; next }
    my $kind = substr($_, 0, 1);
    next if $kind eq "-" || $kind eq "\\";
    my $n = $line++;
    $_ = substr($_, 1);
    chomp;
    my $prose_file = $file =~ /\.(?:md|markdown|txt|rst)$/i;
    if ($prose_file && /^\s*(?:```|~~~)/) { $fence = !$fence; next }
    next unless $kind eq "+";
    my $text;
    if ($prose_file) {
        next if $fence;
        $text = $_;
    } elsif (m{^\s*(?://[/!]?|#(?![\[!A-Za-z])|--|/\*+|\*(?!/))\s?(.*)$}) {
        $text = $1;
    } elsif (m{\s(?://[/!]?|/\*+)\s(.*)$}) {
        $text = $1;
    } else {
        next;
    }
    my $shown = $text;
    $text =~ s/`[^`]*`//g;
    $text =~ s/"[^"]*"//g;
    $text =~ s/\xe2\x80\x9c.*?\xe2\x80\x9d//g;
    my @why;
    push @why, "style" if $text =~ /\xe2\x80\x94|\*[a-z]|; [a-z]| is (?:what|how|where) |\b(?:says|wants|decides|knows|answers|learns|carries|seam|rings|owing|burns|eats|costs)\b/;
    push @why, "nothing"
        if $text =~ /\b[a-z]+(?:s|ed) nothing\b|\b(?:to|will|would|can|could|may|must|should) [a-z]+ nothing\b/
        && $text !~ /\b(?:do|does|did|has|had|have|is|was|be|means?) nothing\b|\bnothing (?:but|beyond|else|left|more|to|about|[a-z]+-[a-z]+)\b/;
    next unless @why;
    $hits++;
    print "$file:$n: [", join(",", @why), "] $shown\n";
    END { exit($hits ? 1 : 0) }
'
