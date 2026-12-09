# shellcheck shell=bash

# Git identity setup, called before dotfiler replaces the managed configuration.
git_setup() {
    local field value fallback
    for field in name email; do
        if git config --file "${HOME}/.gitconfig.local" "user.${field}" &>/dev/null; then
            continue
        fi
        if [[ $field == name ]]; then
            fallback=${df_git_user-}
        else
            fallback=${df_git_email-}
        fi
        value=$(git config --global --includes "user.${field}" || true)
        value=${value:-$fallback}
        if [[ -n $value ]]; then
            git config --file "${HOME}/.gitconfig.local" "user.${field}" "$value"
        fi
    done
}
