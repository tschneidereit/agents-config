# agents-config

My user-level instructions for coding agents, shared across machines and cloud sessions.
[`AGENTS.md`](AGENTS.md) holds writing rules for code comments, documentation and commit messages.
[`check-prose.sh`](check-prose.sh) finds the mechanical violations of those rules in a git diff.

## Installing in Claude Code on a machine

```sh
git clone https://github.com/tschneidereit/agents-config ~/agents-config
~/agents-config/claude-install.sh
```

`claude-install.sh` appends a line importing the repository's `AGENTS.md` to `~/.claude/CLAUDE.md`, the
user-level instructions of [Claude Code](https://code.claude.com). The rest of that file isn't
changed, and the file is created if it doesn't exist. Running the script again doesn't add a
second import. Because the file is imported rather than copied, `git pull` updates the rules.

`AGENTS.md` refers to `check-prose.sh` by the path `~/agents-config/check-prose.sh`, so clone the
repository to that location. To uninstall, delete the import line from `~/.claude/CLAUDE.md`.

## Installing in Claude Code on the web

Cloud sessions don't load `~/.claude` from your machines. Add this line to the setup script of
your cloud environment:

```sh
if [ -d ~/agents-config ]; then git -C ~/agents-config pull --ff-only; else git clone --depth 1 https://github.com/tschneidereit/agents-config ~/agents-config; fi && ~/agents-config/claude-install.sh
```

After the setup script has run, `/context` in a new session lists `~/.claude/CLAUDE.md` under
Memory files.

## Checking a diff

```sh
~/agents-config/check-prose.sh            # uncommitted changes, staged or not
~/agents-config/check-prose.sh main...    # everything on the current branch
```

Arguments are passed to `git diff`. Without arguments, untracked files are checked too. The script
reports added lines of Markdown and text files, and added comments in other files, that match its
patterns for the rules in `AGENTS.md`. Code spans, double-quoted text and fenced code blocks are
ignored. It needs `perl`.
