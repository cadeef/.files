# Cade’s dotfiles

These are my dotfiles, they aren't unique, there are many others.

Snag anything you like if you find it useful.

Run `dotfiler` from a configured Bash shell to install and reload the settings in
that same shell. To enable this in an already open shell, first run
`source ~/.files/bash.d/functions.sh`.

Running the executable directly (`./dotfiler`) only installs the files; afterward,
run `source ~/.bash_profile` to reload the current shell.

Configuration updates do not install or upgrade software. Install tools separately
from the checkout with `bash scripts/install-tools.sh`.

The installation directory is always `~/.files`; `df_install_dir` is no longer used.
