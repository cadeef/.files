#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

# Exercise the macOS completion path in a noninteractive test shell. The
# loader reads Git and rg completion scripts from /opt/homebrew.
export OSFAMILY=Darwin
PS1='test> '
# shellcheck disable=SC1091
source bash.d/tab_complete.sh

# Before the first Tab, g uses the lazy loader and the real handlers are absent.
[[ $(complete -p g) == *'-F _dotfiles_load_completions'* ]]
if declare -F __git_wrap__git_main >/dev/null || declare -F _rg >/dev/null; then
    echo 'Completions loaded before their first use' >&2
    exit 1
fi
# Status 124 tells Bash to retry completion with the newly registered handlers.
if _dotfiles_load_completions; then
    echo 'Expected Bash completion retry status' >&2
    exit 1
else
    [[ $? -eq 124 ]]
fi

complete -p git g rg >/dev/null
# Reloading the profile must preserve the real completion handlers.
# shellcheck disable=SC1091
source bash.d/tab_complete.sh
[[ $(complete -p g) == *'-F __git_wrap__git_main'* ]]

# Fill in the variables Bash normally provides when Tab is pressed, then call
# each handler directly and look for the expected candidate in COMPREPLY.
COMP_WORDS=(g che)
COMP_CWORD=1
COMP_LINE='g che'
COMP_POINT=5
__git_wrap__git_main
[[ " ${COMPREPLY[*]} " == *" checkout "* ]]

COMP_WORDS=(rg --ver)
COMP_CWORD=1
_rg
[[ " ${COMPREPLY[*]} " == *" --version "* ]]

# shellcheck disable=SC1091
source bash.d/aliases.sh
# Check lsd with an explicit path and with the current directory as its default.
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
mkdir "$test_dir/directory with spaces"
touch "$test_dir/regular-file"
listing=$(lsd "$test_dir")
[[ "$listing" == *'directory with spaces/'* ]]
[[ "$listing" != *regular-file* ]]
listing=$(cd "$test_dir" && lsd)
[[ "$listing" == *'directory with spaces/'* ]]

# Exercise the capture pipeline without sudo or live network traffic.
sudo() {
    [[ "$*" == 'tcpdump -n -s 0 -A -l tcp port 80' ]] || return 1
    printf '%s\n' '...GET /example HTTP/1.1' 'Host: example.com' '...POST /submit HTTP/1.0'
}
# Evaluate the stored alias body because this shell has alias expansion disabled.
# The expected output keeps only HTTP request lines and removes packet prefixes.
requests=$(eval "${BASH_ALIASES[sniff]}")
[[ "$requests" == $'GET /example HTTP/1.1\nPOST /submit HTTP/1.0' ]]
