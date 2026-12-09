#!/usr/bin/env bash

set -euo pipefail
cd -- "$(dirname -- "$0")/.."
repo_dir=$PWD
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export HOME="$test_dir/home"
export TMPDIR="$test_dir"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
export GIT_CONFIG_NOSYSTEM=1
mkdir -p "$HOME" "$test_dir/remote repo"
fixture="$test_dir/remote repo"
cp -R dotfiler dots bash.d scripts "$fixture/"
# Exercise remote copying without installing tools or changing system links.
printf 'exit 99\n' > "$fixture/scripts/install-tools.sh"
for script in post_50-bincreate.sh post_50-symlinks.sh; do
    printf ':\n' > "$fixture/scripts/$script"
done
git -C "$fixture" init -q
git -C "$fixture" add .
git -C "$fixture" -c core.hooksPath=/dev/null -c user.name=Fixture \
    -c user.email=fixture@example.com commit -qm fixture
export df_install_dir="$test_dir/unsupported-location"
export df_repo_url="$fixture"
export df_repo_ref
df_repo_ref=$(git -C "$fixture" rev-parse HEAD)
git config --global user.name 'Existing User'
git config --global user.email 'existing@example.com'
bash "$repo_dir/dotfiler" --force
[[ -f "$HOME/.bash_profile" && ! -L "$HOME/.bash_profile" ]]
[[ -f "$HOME/.files/bash.d/functions.sh" ]]
[[ -x "$HOME/.files/bin/dotfiler" ]]
[[ ! -e "$df_install_dir" ]]
if grep -q df_install_dir "$HOME/.files/config"; then exit 1; fi
[[ $(git config --global --includes user.name) == 'Existing User' ]]
[[ $(git config --global --includes user.email) == 'existing@example.com' ]]
# A second remote installation must preserve local settings too.
git config --file "$HOME/.gitconfig.local" user.name 'Local User'
bash "$HOME/.files/bin/dotfiler" --force
[[ $(git config --global --includes user.name) == 'Local User' ]]
