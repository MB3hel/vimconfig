# vimconfig

This repo holds my vim and neovim configuration

- vim setup does not use plugins and is intended to be usable in scenarios where I am unable to install plugins / neovim
- neovim is setup using plugins to add additional features

Init files:

- `vimrc` is loaded by vim and neovim
- `init.lua` is loaded by neovim only (loads `vimrc`)
- `~/.vimrc_overrides` is loaded by both and is persistent, but system specific

Many functions are available that can be called from a `.lvimrc` file in a 
project directory (`:source .lvimrc`)

## Versions

- nvim 0.11.0+
- vim (probably any recentish version)

## Installation

Run install.py

```sh
cd ~
git clone git@github.com:MB3hel/vimconfig.git .vimconfig
cd ~/.vimconfig
python3 install.py
```

Running the install script will create symlinks to the correct files (requires admin or developer mode on windows).

## Updates

```sh
cd ~/.vimconfig
git pull
python3 install.py
```

## Remote Install

- Install locally first on a machine with internet access
- Run `install.py --send username@remotehost` on the local machine
- On the remote machine run `install.py --offline`

## Example .lvimrc commands

```sh
:set cc=120
:IntentTabs 4
:IntentSpaces 4
```

## PuTTY

Vim inside PuTTY has some "fun" quirks

- Number pad: Disable applicatoin keypad mode in PuTTY features menu or the numpad keys do really
  dumb things inside vim

- Cursor shape:
    - Cursor shape via standard DECSCUSR sequences is not supported in PuTTY. It does support a very
      limited use of some different sequences though. To make thse work, the IN_PUTTY env var must
      be set to 1 in which case the vim configs in this repo will attempt to use those more limited
      options.

    - When configured as described below, vim should be able to switch between a line and block
      cursor dynamically when running under PuTTY. Blinking cannot be changed. This also appears
      to work only on PuTTY on Windows (not Linux).

    - PuTTY must be configured to use a LINE cursor (not BLOCK) by default.

    - My shellconfigs repo both sets IN_PUTTY when it detects putty, and emits a sequence to switch back
      to a block cursor upon shell startup. Thus, the "default" appears to be block (despite being set
      as line in the PuTTY GUI). And vim will be able to emit non-standard PuTTY

    - NOTE: tmux will break this. TODO: Fix

- Colors: Even though PuTTY supports 256 colors (and this config will respond correctly), tmux
  inside PuTTY doesn't always handle this proprely if the terminal type in PuTTY is set to xterm.
  Setting it to xterm-256color is usually required inside tmux for vim to be able to configure
  colors properly (tmux won't handle it right otherwise)
