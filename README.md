# Dotfiles

Shared terminal configuration for macOS, native Linux, and Windows through WSL.

## Install

```bash
git clone <repo-url> ~/dotfiles
cd ~/dotfiles
./setup.sh --dry-run
./setup.sh
```

The setup is safe to rerun. Existing destinations are timestamped and moved aside before symlinks are created. A single section can be run with, for example, `./setup.sh dotfiles` or `./setup.sh packages`.

## Platform split

| Shared everywhere | macOS only | Linux/WSL |
| --- | --- | --- |
| fish, Neovim, tmux, TPM, tmux-sessionizer, Rust, Pi | Homebrew/Brewfile, AeroSpace, Ghostty link, macOS defaults, key remap | apt packages from `packages/apt.txt` |

Fish's common configuration is `fish/config.fish`. Platform additions live in:

- `fish/conf.d/platform-macos.fish`
- `fish/conf.d/platform-linux.fish`
- `fish/conf.d/platform-wsl.fish`

WSL is Linux, not a third native Windows target. Run `setup.sh` inside the WSL distribution. Windows Terminal, its font, Windows applications, and Windows keyboard settings must be configured on the Windows side. AeroSpace and macOS settings are skipped automatically. Ghostty is not linked in WSL because the terminal host runs outside the distribution.

The apt setup creates `~/.local/bin/fd` and `~/.local/bin/bat` compatibility links for Debian's `fdfind` and `batcat` executable names. Optional tools such as `starship`, `zoxide`, `eza`, `lazygit`, and `bun` can be installed separately; the fish config checks for optional commands before initializing them.
