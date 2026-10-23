#!/usr/bin/env bash
#
# macOS setup: Homebrew, dotfile symlinks, shell, macOS defaults, key remap.
#
#   ./setup.sh              # run everything
#   ./setup.sh --dry-run    # print what would happen, change nothing
#   ./setup.sh packages     # run one section (see SECTIONS below)
#
# Safe to re-run. Every step checks before acting, and existing dotfiles are
# moved aside rather than clobbered.
#
# Expected layout — this script lives at the root of your dotfiles repo:
#
#   dotfiles/
#   ├── setup.sh
#   ├── Brewfile
#   ├── bin/tmux-sessionizer
#   ├── fish/config.fish
#   ├── nvim/…
#   ├── tmux/tmux.conf
#   ├── ghostty/config
#   └── aerospace/{aerospace.toml,presentation.sh}

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DRY_RUN=0
SECTIONS="packages rust shell dotfiles tmux macos keyboard"

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    -h|--help) sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) SECTIONS="$arg" ;;
  esac
done

bold() { printf '\n\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
skip() { printf '  \033[2m–\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '  \033[2m$ %s\033[0m\n' "$*"
  else
    "$@"
  fi
}

has_section() { printf '%s' "$SECTIONS" | tr ' ' '\n' | grep -qx "$1"; }

# Move an existing path aside instead of destroying it, then symlink.
link() {
  local src="$1" dest="$2"
  if [ ! -e "$src" ]; then
    warn "missing in repo, skipping: $src"
    return 0
  fi
  if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
    skip "already linked: $dest"
    return 0
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    local backup="$dest.bak-$(date +%Y%m%d%H%M%S)"
    run mv "$dest" "$backup"
    warn "moved existing $dest -> $(basename "$backup")"
  fi
  run mkdir -p "$(dirname "$dest")"
  run ln -s "$src" "$dest"
  ok "linked $dest"
}

# ============================================================== packages ===

if has_section packages; then
  bold "Homebrew"

  if ! command -v brew >/dev/null 2>&1; then
    warn "Homebrew not found — installing (this will prompt for your password)"
    run /bin/bash -c \
      "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  else
    ok "Homebrew present: $(brew --version | head -1)"
  fi

  # Apple silicon installs to /opt/homebrew, Intel to /usr/local. Put it on
  # PATH for the rest of this script regardless of what the shell had.
  if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi

  bold "Installing from Brewfile"
  run brew bundle --file="$DOTFILES/Brewfile"
  ok "brew bundle complete"

  bold "Pi (AI agent harness)"
  if [ -x "$HOME/.local/bin/pi" ]; then
    skip "pi already installed: $("$HOME/.local/bin/pi" --version 2>/dev/null || echo unknown)"
  else
    run curl -fsSL https://pi.dev/install.sh | sh
    ok "pi installed"
  fi
fi

BREW_PREFIX="$(brew --prefix 2>/dev/null || echo /opt/homebrew)"

# ================================================================== rust ===

if has_section rust; then
  bold "Rust toolchain"

  if [ -x "$HOME/.cargo/bin/rustup" ]; then
    skip "rustup already installed: $("$HOME/.cargo/bin/rustc" --version 2>/dev/null || echo unknown)"
  else
    # Official installer; --no-modify-path because dotfiles manages PATH via config.fish
    run curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
      | sh -s -- -y --no-modify-path
    ok "rust toolchain installed"
  fi
fi

# ================================================================= shell ===

if has_section shell; then
  bold "Making fish the login shell"

  FISH="$BREW_PREFIX/bin/fish"
  if [ ! -x "$FISH" ] && [ "$DRY_RUN" -eq 0 ]; then
    warn "fish not installed yet — run the packages section first"
  else
    if grep -qxF "$FISH" /etc/shells 2>/dev/null; then
      skip "$FISH already in /etc/shells"
    else
      # Homebrew shells must be whitelisted before chsh will accept them.
      run sudo sh -c "echo '$FISH' >> /etc/shells"
      ok "added $FISH to /etc/shells"
    fi

    CURRENT_SHELL="$(dscl . -read "/Users/$USER" UserShell 2>/dev/null | awk '{print $2}')"
    if [ "$CURRENT_SHELL" = "$FISH" ]; then
      skip "login shell already fish"
    else
      warn "changing login shell (prompts for your password)"
      run chsh -s "$FISH"
      ok "login shell set to fish"
    fi
  fi
fi

# ============================================================== dotfiles ===

if has_section dotfiles; then
  bold "Linking dotfiles"

  link "$DOTFILES/fish"              "$HOME/.config/fish"
  link "$DOTFILES/nvim"              "$HOME/.config/nvim"
  link "$DOTFILES/tmux"              "$HOME/.config/tmux"
  link "$DOTFILES/ghostty"           "$HOME/.config/ghostty"
  link "$DOTFILES/aerospace"         "$HOME/.config/aerospace"
  link "$DOTFILES/tmux-sessionizer"  "$HOME/.config/tmux-sessionizer"

  bold "Installing scripts to ~/.local/bin"
  run mkdir -p "$HOME/.local/bin"
  link "$DOTFILES/bin/tmux-sessionizer" "$HOME/.local/bin/tmux-sessionizer"
  if [ -f "$DOTFILES/bin/tmux-sessionizer" ]; then
    run chmod +x "$DOTFILES/bin/tmux-sessionizer"
  fi
  if [ -f "$DOTFILES/aerospace/presentation.sh" ]; then
    run chmod +x "$DOTFILES/aerospace/presentation.sh"
  fi
fi

# ================================================================== tmux ===

if has_section tmux; then
  bold "tmux plugin manager"

  TPM_DIR="$HOME/.tmux/plugins/tpm"
  if [ -d "$TPM_DIR/.git" ]; then
    skip "tpm already cloned"
    run git -C "$TPM_DIR" pull --ff-only
  else
    run git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
    ok "cloned tpm"
  fi

  # Installs whatever `set -g @plugin` lines are in tmux.conf. Needs tmux.conf
  # already linked, which is why this runs after the dotfiles section.
  if [ -f "$HOME/.config/tmux/tmux.conf" ]; then
    run "$TPM_DIR/bin/install_plugins"
    ok "tmux plugins installed"
  else
    warn "no ~/.config/tmux/tmux.conf yet — skipping plugin install"
  fi
fi

# ================================================================= macOS ===

if has_section macos; then
  bold "macOS defaults"

  # Dock
  run defaults write com.apple.dock autohide -bool true
  run defaults write com.apple.dock show-recents -bool false
  # Stop macOS reordering Spaces — AeroSpace depends on stable ordering.
  run defaults write com.apple.dock mru-spaces -bool false

  # true = a Space spans all displays, i.e. "Displays have separate Spaces"
  # is OFF. AeroSpace recommends this. Needs a logout.
  run defaults write com.apple.spaces spans-displays -bool true

  # Keyboard: fast repeat, and hold-to-repeat instead of the accent popup.
  run defaults write NSGlobalDomain KeyRepeat -int 2
  run defaults write NSGlobalDomain InitialKeyRepeat -int 15
  run defaults write NSGlobalDomain ApplePressAndHoldEnabled -bool false

  # Finder
  run defaults write NSGlobalDomain AppleShowAllExtensions -bool true
  run defaults write com.apple.finder FXPreferredViewStyle -string "Nlsv"

  run killall Dock || true
  run killall Finder || true
  ok "defaults written (some need a logout)"
fi

# ============================================================== keyboard ===

if has_section keyboard; then
  bold "Swapping Escape and Caps Lock"

  # hidutil mappings do not survive a reboot, so this goes in a LaunchAgent
  # rather than being applied once.
  #   0x700000039 = Caps Lock, 0x700000029 = Escape
  PLIST="$HOME/Library/LaunchAgents/com.local.keyswap.plist"
  MAPPING='{"UserKeyMapping":[{"HIDKeyboardModifierMappingSrc":0x700000039,"HIDKeyboardModifierMappingDst":0x700000029},{"HIDKeyboardModifierMappingSrc":0x700000029,"HIDKeyboardModifierMappingDst":0x700000039}]}'

  if [ "$DRY_RUN" -eq 1 ]; then
    printf '  \033[2m$ write %s and bootstrap it\033[0m\n' "$PLIST"
  else
    mkdir -p "$HOME/Library/LaunchAgents"
    cat > "$PLIST" <<PLISTEOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.local.keyswap</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/hidutil</string>
    <string>property</string>
    <string>--set</string>
    <string>$MAPPING</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
</dict>
</plist>
PLISTEOF
    launchctl bootout "gui/$UID/com.local.keyswap" 2>/dev/null || true
    launchctl bootstrap "gui/$UID" "$PLIST"
    ok "key swap agent installed and loaded"
    ok "verify: hidutil property --get UserKeyMapping"
  fi
fi

# ================================================================== done ===

bold "Done"
cat <<'NEXTEOF'
  Manual steps that can't be scripted:

  1. AeroSpace needs Accessibility permission.
     System Settings > Privacy & Security > Accessibility.
     Launch it once (open -a AeroSpace) to trigger the prompt.

  2. Raycast: finish onboarding, then CLEAR its own hotkey in
     Settings > General. AeroSpace owns alt-d and calls `open -a Raycast`.

  3. Log out and back in for "Displays have separate Spaces" to take effect.

  4. Ghostty on macOS 27: if the tab bar renders wrong (tabs stacked in the
     corner), set `macos-titlebar-style = native` in ghostty/config. Fixed
     upstream but not in a stable release yet.

  Re-run any single section, e.g.:
     ./setup.sh macos
NEXTEOF
