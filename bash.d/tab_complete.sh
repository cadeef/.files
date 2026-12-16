# shellcheck shell=bash

# Add tab completion for SSH hostnames based on ~/.ssh/config, ignoring wildcards
[[ -r "${HOME}/.ssh/config" ]] && complete -o "default" -o "nospace" -W "$(grep "^Host" "${HOME}/.ssh/config" | grep -v "[?*]" | cut -d " " -f2 | tr ' ' '\n')" scp sftp ssh

# Add tab completion for `defaults read|write NSGlobalDomain`
# You could just use `-g` instead, but I like being explicit
complete -W "NSGlobalDomain" defaults

# Load the selected Homebrew completions on their first use.
if [[ $OSFAMILY == 'Darwin' && -z ${_dotfiles_completions_loaded-} ]]; then
    _dotfiles_load_completions() {
        local prog
        complete -r brew gh git gitk g rg

        # Disable auto-loading from completion directories.
        export BASH_COMPLETION_DIR="duh"
        export BASH_COMPLETION_COMPAT_DIR="$BASH_COMPLETION_DIR"

        # shellcheck disable=SC1091
        [[ -r "/opt/homebrew/etc/profile.d/bash_completion.sh" ]] && . "/opt/homebrew/etc/profile.d/bash_completion.sh"

        for prog in brew brew-services gh git-completion.bash rg; do
            # shellcheck disable=SC1090
            [[ -r "/opt/homebrew/etc/bash_completion.d/${prog}" ]] && . "/opt/homebrew/etc/bash_completion.d/${prog}"
        done

        if type __git_complete &> /dev/null; then
            __git_complete g git
        fi
        _dotfiles_completions_loaded=1
        # Ask Bash to retry this completion using the newly installed handler.
        return 124
    }
    complete -o bashdefault -o default -F _dotfiles_load_completions brew gh git gitk g rg
elif type __git_complete &> /dev/null; then
    __git_complete g git
fi

# Load just's on-demand expansion
# shellcheck source=/dev/null
source <(just --completions bash)
