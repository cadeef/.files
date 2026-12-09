#!/usr/bin/env bash

set -euo pipefail
repo_dir=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
test_home=$(mktemp -d)
trap 'rm -rf "$test_home"' EXIT

for test in "$repo_dir"/tests/*.sh; do
    [[ $test == "$repo_dir/tests/run.sh" ]] && continue
    printf 'Running %s\n' "${test##*/}"
    env HOME="$test_home" GIT_CONFIG_GLOBAL="$test_home/.gitconfig" \
        GIT_CONFIG_NOSYSTEM=1 bash "$test"
done
