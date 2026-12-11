# My dotfiles

This directory contains the dotfiles for my system

## Installation

On a fresh Ubuntu desktop (24.04 LTS or newer, x86_64):

```bash
$ sudo apt install git
$ git clone https://github.com/noahdgrant/dotfiles.git ~/.dotfiles
$ ~/.dotfiles/scripts/install.sh
```

The script installs the tools, then links the dotfiles with GNU Stow. An existing
file that is in the way is renamed to `<name>.pre-dotfiles`. It is safe to run
again.

Run only some sections by naming them. `--list` shows them all:

```bash
$ ~/.dotfiles/scripts/install.sh rust embedded
$ ~/.dotfiles/scripts/install.sh --list
```

`i3`, `extras` and `android` only run when you name them.

Log out and back in when it finishes.

### Tmux

Start tmux and press `M-a + I` (Alt-a, then Shift-i) to install plugins

### Neovim

Start Neovim, wait for everything to install, and then restart Neovim
