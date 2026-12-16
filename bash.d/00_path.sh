# shellcheck shell=bash

_dotfiles_paths=("$HOME/bin" "$HOME/.local/bin" "$HOME/.files/bin" "$HOME/.cargo/bin")
for path in "${_dotfiles_paths[@]}"; do
    case ":$PATH:" in
        *":$path:"*) ;;
        *) PATH="$path:$PATH" ;;
    esac
done

case $OSFAMILY in
    Darwin) _dotfiles_brew_prefix=/opt/homebrew ;;
    Linux) _dotfiles_brew_prefix=/home/linuxbrew/.linuxbrew ;;
    *) _dotfiles_brew_prefix= ;;
esac

if [[ -n $_dotfiles_brew_prefix ]]; then
    # Remove inherited copies before prepending, with bin ahead of sbin.
    _dotfiles_path_tail=:$PATH:
    for path in "$_dotfiles_brew_prefix/bin" "$_dotfiles_brew_prefix/sbin"; do
        while [[ $_dotfiles_path_tail == *":$path:"* ]]; do
            _dotfiles_path_tail=${_dotfiles_path_tail/":$path:"/:}
        done
    done
    _dotfiles_path_tail=${_dotfiles_path_tail#:}
    PATH="$_dotfiles_brew_prefix/bin:$_dotfiles_brew_prefix/sbin:${_dotfiles_path_tail%:}"
fi

export PATH
unset path _dotfiles_paths _dotfiles_brew_prefix _dotfiles_path_tail
