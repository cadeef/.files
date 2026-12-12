# shellcheck shell=bash

# Load iterm shell integration (it uses PROMPT for tracking)
if [[ -f "${HOME}/.iterm2_shell_integration.bash" ]]; then
    # shellcheck disable=SC1091
    source "${HOME}/.iterm2_shell_integration.bash"
fi

# Initialize atuin
if [[ -z ${_dotfiles_atuin_loaded-} ]] && command -v atuin &>/dev/null; then
    eval "$(atuin init bash)"
    _dotfiles_atuin_loaded=1
fi

# Fire direnv
if [[ -z ${_dotfiles_direnv_loaded-} ]] && command -v direnv &>/dev/null; then
    eval "$(direnv hook bash)"
    _dotfiles_direnv_loaded=1
fi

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

# Arm bash-preexec after the first prompt's hooks, including iTerm2's.
if [[ -n ${__bp_install_string:-} && ${PROMPT_COMMAND:-} == *"$__bp_install_string"* ]]; then
    PROMPT_COMMAND=${PROMPT_COMMAND/"$__bp_install_string"/:}
    PROMPT_COMMAND+=$'\n'$__bp_install_string
fi
