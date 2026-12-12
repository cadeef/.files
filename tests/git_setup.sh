#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
# Isolate both Git configuration files and ignore the host's system config.
export HOME="$test_dir"
export GIT_CONFIG_GLOBAL="$test_dir/.gitconfig"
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

# Setup saves the identity locally before installation replaces the managed config.
git_setup
cp dots/.gitconfig "$GIT_CONFIG_GLOBAL"
[[ $(git config --global --includes user.email) == "$df_git_email" ]]
[[ $(git config --global --includes user.name) == "$df_git_user" ]]

# Installation preserves an identity that is already configured.
df_git_email='other@example.com'
df_git_user='Other User'
git_setup
[[ $(git config --global --includes user.email) == 'test@example.com' ]]
[[ $(git config --global --includes user.name) == 'Test User' ]]

# Migrate an existing global identity before replacing the managed file.
rm "$HOME/.gitconfig.local"
git config --global --includes user.name 'Existing User'
git config --global --includes user.email 'existing@example.com'
git_setup
cp dots/.gitconfig "$GIT_CONFIG_GLOBAL"
[[ $(git config --global --includes user.name) == 'Existing User' ]]
[[ $(git config --global --includes user.email) == 'existing@example.com' ]]
