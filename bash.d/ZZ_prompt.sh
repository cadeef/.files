# shellcheck shell=bash

# Load iterm shell integration (it uses PROMPT for tracking)
if [[ -f "${HOME}/.iterm2_shell_integration.bash" ]]; then
    # shellcheck disable=SC1091
    source "${HOME}/.iterm2_shell_integration.bash"
fi

# Initialize atuin
eval "$(atuin init bash)"

# Fire direnv
eval "$(direnv hook bash)"

# Fire starship
if ! declare -F starship_precmd &> /dev/null; then
    eval "$(starship init bash --print-full-init)"
fi

function set_win_title(){
    local title=${PWD##*/}
    printf '\033]0; %s \007' "${title:-/}"
}
# shellcheck disable=SC2034
starship_precmd_user_func="set_win_title"
