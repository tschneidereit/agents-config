#!/bin/sh
# Adds an import of this repository's `AGENTS.md` to `~/.claude/CLAUDE.md`, the user-level
# instructions that Claude Code loads in every session.
#
# The import line is appended to the end of the file. `~/.claude` and the file are created if they
# don't exist. If the file already contains the line, it isn't changed. A symlinked
# `~/.claude/CLAUDE.md` is edited at its target.

set -eu

repo=$(cd "$(dirname "$0")" && pwd -P)
target="$HOME/.claude/CLAUDE.md"
import="@$repo/AGENTS.md"

mkdir -p "$HOME/.claude"

if [ -f "$target" ] && grep -qxF "$import" "$target"; then
    echo "$target already imports $repo/AGENTS.md"
    exit 0
fi

# We separate the import from existing content with a blank line. If the file doesn't end in a
# newline, we add one first.
if [ -s "$target" ]; then
    if [ -n "$(tail -c 1 "$target")" ]; then
        printf '\n' >> "$target"
    fi
    printf '\n' >> "$target"
fi
printf '%s\n' "$import" >> "$target"
echo "Added $import to $target"
