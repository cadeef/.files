#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export HOME="$test_dir"
export STARSHIP_CACHE="$test_dir/starship"
export TERM=xterm-256color

# Keep this test independent of history, direnv, and terminal integrations.
# shellcheck disable=SC2329
atuin() { :; }
# shellcheck disable=SC2329
direnv() { :; }
# shellcheck disable=SC1091
source bash.d/00_bash-preexec.sh
# shellcheck disable=SC1091
source bash.d/ZZ_prompt.sh

[[ $(PWD=/ set_win_title) == $'\033]0; / \007' ]]
[[ $(PWD='/tmp/directory with spaces' set_win_title) == $'\033]0; directory with spaces \007' ]]
[[ $(PWD='/tmp/100%' set_win_title) == $'\033]0; 100% \007' ]]
[[ $(PWD='/tmp/back\slash' set_win_title) == $'\033]0; back\\slash \007' ]]
