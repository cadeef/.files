# shellcheck shell=bash

_dotfiles_paths=("$HOME/bin" "$HOME/.local/bin" "$HOME/.files/bin" "$HOME/.cargo/bin")
if [[ $OSFAMILY == Darwin ]]; then
    _dotfiles_paths+=(/opt/homebrew/bin /opt/homebrew/sbin)
elif [[ $OSFAMILY == Linux ]]; then
    _dotfiles_paths+=(/home/linuxbrew/.linuxbrew/bin)
fi

for path in "${_dotfiles_paths[@]}"; do
    case ":$PATH:" in
        *":$path:"*) ;;
        *) PATH="$path:$PATH" ;;
    esac
done
export PATH
unset path _dotfiles_paths
