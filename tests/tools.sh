#!/usr/bin/env bash

set -euo pipefail
cd -- "$(dirname -- "$0")/.."
repo_dir=$PWD
test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export TOOL_LOG="$test_dir/calls"
export PATH="$test_dir:$PATH"
for tool in brew uv uname; do
    cat > "$test_dir/$tool" <<'STUB'
#!/usr/bin/env bash
if [[ ${0##*/} == uname ]]; then
    if [[ ${1-} == -p ]]; then echo arm; else echo Darwin; fi
else
    printf '%s %s\n' "${0##*/}" "$*" >> "$TOOL_LOG"
fi
STUB
    chmod +x "$test_dir/$tool"
done
bash scripts/install-tools.sh
grep -Fx "brew bundle install --file $repo_dir/dots/.Brewfiles/.Brewfile.terminal" "$TOOL_LOG"
grep -Fx "brew bundle install --file $repo_dir/dots/.Brewfiles/.Brewfile.dev" "$TOOL_LOG"
grep -Fx 'uv tool install --upgrade sqlite-utils' "$TOOL_LOG"
grep -Fx 'uv tool install --upgrade pyinstrument' "$TOOL_LOG"
grep -Fx 'uv tool install --upgrade git+ssh://git@github.com/cadeef/chief.git' "$TOOL_LOG"
