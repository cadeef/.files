#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

export OSFAMILY=Darwin
# shellcheck disable=SC1091
source bash.d/tab_complete.sh

complete -p git g rg >/dev/null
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
