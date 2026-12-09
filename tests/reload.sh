#!/usr/bin/env bash

set -e
cd -- "$(dirname -- "$0")/.."
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export HOME="$test_dir"
export OSFAMILY=Darwin
export PATH="/usr/bin:/bin:/opt/homebrew/bin"
export CDPATH='/custom directory'
# shellcheck disable=SC1091
source bash.d/_lib.sh
for platform in Darwin Linux; do
    OSFAMILY=$platform
    # shellcheck disable=SC1091
    source bash.d/00_path.sh
    # shellcheck disable=SC1091
    source bash.d/exports.sh
    expected_path=$PATH
    expected_cdpath=$CDPATH
    # shellcheck disable=SC1091
    source bash.d/00_path.sh
    # shellcheck disable=SC1091
    source bash.d/exports.sh
    [[ $PATH == "$expected_path" && $CDPATH == "$expected_cdpath" ]]
    [[ $CDPATH == *'/custom directory'* ]]
done
