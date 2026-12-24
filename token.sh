#!/bin/sh
# Gives a GitHub token that can read Maria and Joseph, whose repositories are private.
# Takes GITHUB_TOKEN when it is set, else GitHub's command line, else what git itself uses on this computer.
token=${GITHUB_TOKEN:-}
[ -n "$token" ] || token=$(gh auth token 2>/dev/null)
[ -n "$token" ] || token=$(printf 'protocol=https\nhost=github.com\n\n' |
    GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=false git credential fill 2>/dev/null | sed -n 's/^password=//p')
if [ -z "$token" ]; then
    cat >&2 <<'END'
Maria and Joseph are private: downloading them needs a GitHub token.
Create one with “Contents: read-only” on both repositories:
    https://github.com/settings/personal-access-tokens/new
then run, in this terminal, before the same command:
    export GITHUB_TOKEN=the-token
END
    exit 1
fi
printf '%s\n' "$token"
