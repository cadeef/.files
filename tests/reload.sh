#!/usr/bin/env bash

set -e
cd -- "$(dirname -- "$0")/.."
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export HOME="$test_dir"
export CDPATH='/custom directory'
# shellcheck disable=SC1091
source bash.d/_lib.sh
for platform in Darwin Linux; do
    export OSFAMILY=$platform
    case $platform in
        Darwin) brew_prefix=/opt/homebrew ;;
        Linux) brew_prefix=/home/linuxbrew/.linuxbrew ;;
    esac

    # Move inherited Homebrew entries ahead of system and personal bins,
    # even when the inherited PATH contains adjacent copies.
    export PATH="/usr/bin:$brew_prefix/sbin:/bin:$brew_prefix/bin:$brew_prefix/bin"
    expected_path="$brew_prefix/bin:$brew_prefix/sbin:$HOME/.cargo/bin:$HOME/.files/bin:$HOME/.local/bin:$HOME/bin:/usr/bin:/bin"
    # shellcheck disable=SC1091
    source bash.d/00_path.sh
    [[ $PATH == "$expected_path" ]]
    # shellcheck disable=SC1091
    source bash.d/exports.sh
    expected_cdpath=$CDPATH
    # Reloading should preserve the order without adding duplicates.
    # shellcheck disable=SC1091
    source bash.d/00_path.sh
    # shellcheck disable=SC1091
    source bash.d/exports.sh
    [[ $PATH == "$expected_path" && $CDPATH == "$expected_cdpath" ]]
    [[ $CDPATH == *'/custom directory'* ]]
done
