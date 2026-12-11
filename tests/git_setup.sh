#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
# Give git_setup an empty global config and ignore the host's system config.
export GIT_CONFIG_GLOBAL="$test_dir/gitconfig"
export GIT_CONFIG_NOSYSTEM=1

df_git_email='test@example.com'
df_git_user='Test User'
# Sourcing shell configuration must not query or write Git's configuration.
# shellcheck disable=SC2329
git() { return 1; }
# shellcheck disable=SC1091
source bash.d/git.sh
unset -f git
[[ ! -e "$GIT_CONFIG_GLOBAL" ]]

# Calling the setup explicitly writes both identity values to the global config.
git_setup
[[ $(git config --global user.email) == "$df_git_email" ]]
[[ $(git config --global user.name) == "$df_git_user" ]]

# Installation preserves an identity that is already configured.
df_git_email='other@example.com'
df_git_user='Other User'
git_setup
[[ $(git config --global user.email) == 'test@example.com' ]]
[[ $(git config --global user.name) == 'Test User' ]]
