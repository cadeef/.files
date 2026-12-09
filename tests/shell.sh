#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

export OSFAMILY=Darwin
PS1='test> '
# shellcheck disable=SC1091
source bash.d/tab_complete.sh

[[ $(complete -p g) == *'-F _dotfiles_load_completions'* ]]
if declare -F __git_wrap__git_main >/dev/null || declare -F _rg >/dev/null; then
    echo 'Completions loaded before their first use' >&2
    exit 1
fi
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
requests=$(eval "${BASH_ALIASES[sniff]}")
[[ "$requests" == $'GET /example HTTP/1.1\nPOST /submit HTTP/1.0' ]]
