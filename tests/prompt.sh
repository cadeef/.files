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
atuin() { printf '%s\n' 'precmd_functions+=(test_atuin_hook)'; }
# shellcheck disable=SC2329
direnv() { printf '%s\n' 'precmd_functions+=(test_direnv_hook)'; }
preexec_functions=()
precmd_functions=()
# shellcheck disable=SC1091
source bash.d/00_bash-preexec.sh
# shellcheck disable=SC1091
source bash.d/ZZ_prompt.sh

# Use Starship's real initialization. A profile reload should leave both
# Bash hook arrays exactly as they were after the first load.
declare -F starship_precmd >/dev/null
expected_preexec=$(declare -p preexec_functions)
expected_precmd=$(declare -p precmd_functions)
# shellcheck disable=SC1091
source bash.d/00_bash-preexec.sh
# shellcheck disable=SC1091
source bash.d/ZZ_prompt.sh
[[ $(declare -p preexec_functions) == "$expected_preexec" ]]
[[ $(declare -p precmd_functions) == "$expected_precmd" ]]

# Check the full terminal title sequence, including ESC and BEL. Root has an
# explicit title, and spaces, percent signs, and backslashes stay literal.
[[ $(PWD=/ set_win_title) == $'\033]0; / \007' ]]
[[ $(PWD='/tmp/directory with spaces' set_win_title) == $'\033]0; directory with spaces \007' ]]
[[ $(PWD='/tmp/100%' set_win_title) == $'\033]0; 100% \007' ]]
[[ $(PWD='/tmp/back\slash' set_win_title) == $'\033]0; back\\slash \007' ]]

# Exercise the first prompt with iTerm2 integration and a stand-in for Atuin.
ln -s "$PWD/dots/.iterm2_shell_integration.bash" "$HOME/.iterm2_shell_integration.bash"
cat > "$test_dir/bashrc" <<'EOF'
unset ITERM_SHELL_INTEGRATION_INSTALLED
atuin() {
    printf '%s\n' 'preexec_functions+=(_record_command)'
}
direnv() { :; }
_record_command() {
    printf '%s\n' "$1" >> "$HOME/captured"
}
source bash.d/00_bash-preexec.sh
source bash.d/ZZ_prompt.sh
# Allow bash-preexec's DEBUG trap to run with redirected output in this test.
__bp_delay_install=1
EOF

HISTFILE="$test_dir/history" bash --noprofile --rcfile "$test_dir/bashrc" -i \
    > "$test_dir/transcript" 2>&1 <<'EOF'
echo first-command
echo second-command
EOF
if [[ ! -f "$HOME/captured" || $(< "$HOME/captured") != $'echo first-command\necho second-command' ]]; then
    cat "$test_dir/transcript" >&2
    printf 'Expected the history hook to capture both commands\n' >&2
    exit 1
fi
