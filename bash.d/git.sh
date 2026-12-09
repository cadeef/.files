# shellcheck shell=bash

# Git identity setup, called by dotfiler during installation.

git_setup() {
    # $df_* are loaded by dotfiler from ${HOME}/.files/config.
    # shellcheck disable=SC2154
    if [[ -n ${df_git_email-} ]] && ! git config --global user.email &>/dev/null; then
        git config --global user.email "${df_git_email}"
    fi
    if [[ -n ${df_git_user-} ]] && ! git config --global user.name &>/dev/null; then
        git config --global user.name "${df_git_user}"
    fi
}
