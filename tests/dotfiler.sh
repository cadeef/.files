#!/usr/bin/env bash

set -e
cd "$(dirname "$0")/.."

test_dir=$(mktemp -d)
trap 'rm -rf "$test_dir"' EXIT
export HOME="$test_dir"
export PATH="$test_dir:$PATH"

cat > "$test_dir/dotfiler" <<'EOF'
#!/usr/bin/env bash
[[ $# -eq 1 && $1 == '--force' ]] || exit 99
exit "${INSTALL_STATUS:-0}"
EOF
chmod +x "$test_dir/dotfiler"
printf '%s\n' 'dotfiler_settings=reloaded' > "$HOME/.bash_profile"

# shellcheck disable=SC1091
source bash.d/functions.sh
original_options=$-
original_directory=$PWD
dotfiler --force
[[ $dotfiler_settings == reloaded ]]
[[ $- == "$original_options" && $PWD == "$original_directory" ]]

unset dotfiler_settings
export INSTALL_STATUS=42
if dotfiler --force; then
    echo 'Expected installer failure' >&2
    exit 1
else
    [[ $? -eq 42 ]]
fi
[[ ! -v dotfiler_settings ]]
