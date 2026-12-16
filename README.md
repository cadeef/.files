# Cade’s dotfiles

Personal Bash settings, application configuration, and development tools.
Snag anything you find useful.

## Install and update

From a checkout, run `bash ./dotfiler`. The installer clones the configured remote
and copies its files into your home directory and `~/.files`, then installs tools.
Unpushed checkout
changes are not installed. Existing managed files are overwritten; review or back
up local changes first. Files removed from the remote are not automatically removed
from an existing installation.

From a configured Bash shell, run `dotfiler` to install and reload settings in that
same shell. To enable the wrapper in an already open shell, first run
`source ~/.files/bash.d/functions.sh`.

Running the executable directly (`./dotfiler`) installs files and tools. Afterward, run
`source ~/.bash_profile` to reload the current shell, or `reload` for a fresh login
shell. `--force` skips the installer's confirmation prompt.

The installation directory is always `~/.files`; `df_install_dir` is no longer used.
The existing macOS convenience links (`~/as`, `~/icloud`, and `~/bin/subl`) are still
created by the post-install scripts. Configuration files are copied, not linked.

## Local settings

The installer creates `~/.files/config`, a sourced Bash file. It supports:

- `df_repo_url`: remote Git URL; defaults to `https://github.com/cadeef/.files.git`.
- `df_repo_ref`: branch, tag, or commit; empty means the remote's default branch.
- `df_git_user` and `df_git_email`: initial Git identity if none is already set.

Existing Git identity is preserved in `~/.gitconfig.local` before the managed
`.gitconfig` is replaced. Put other machine-specific Git overrides in that local
file too. It is included after the shared settings and is never copied from this
repository.

To install changes from a development branch, push it and set `df_repo_ref` to that
branch in `~/.files/config` before running `dotfiler`.

## Tools and platforms

Every `dotfiler` run installs tools as part of the same workflow. It installs
Homebrew if needed, applies the terminal Brewfile, applies the dev Brewfile on
macOS, and installs or upgrades the listed uv tools. The private `chief` repository
and private Homebrew tap require GitHub SSH access.

`scripts/install-tools.sh` is an internal helper called by `dotfiler`; no separate
command is required.

The primary setup assumes macOS with Homebrew at `/opt/homebrew` and Homebrew Bash.
Linux paths and WSL helpers exist, but they are not a fully verified cross-platform
bootstrap. macOS's system Bash does not support all the configured shell options.

## Repository layout

- `dots/`: files copied into the home directory, including both Brewfiles.
- `bash.d/`: sourced in filename order by `.bash_profile`; path and prompt files
  use names that control their loading order.
- `scripts/`: tool installation and other helpers called explicitly by `dotfiler`.
- `tests/`: shell regression checks using temporary settings and stubbed tools.
- `misc/`: fonts, iTerm2 color presets, and Sublime settings for manual installation.

## Git branch cleanup

Run `git dm --dry-run` to preview cleanup or `git dm` to delete merged local
branches. It checks the current default branch and branch tips on `origin`.
For a GitHub.com `origin`, it uses the authenticated `gh` CLI to check pull
requests in that repository, including squash and rebase merges. An open pull
request or a different, unmerged tip on `origin` keeps the local branch.
A failed remote or GitHub check stops cleanup before any deletion.

## Checks

Run all tests from a checkout:

```sh
bash tests/run.sh
```

The suite expects Homebrew Bash, Starship, and the Homebrew Git and ripgrep
completion files at `/opt/homebrew/etc/bash_completion.d`. Installation tests clone
a temporary local fixture and stub provisioning and system-link helpers. They do
not install packages or apply dotfiles to your actual home directory.

The pre-commit configuration also runs whitespace, YAML, TOML, large-file, and
ShellCheck checks. Run those with `prek run --all-files` (or `pre-commit run
--all-files`).
