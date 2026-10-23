if command -q zoxide
    alias j z
end

alias gst "git status"
alias gaa "git add --all"
alias ga. "git add ."
alias gds "git diff --staged"
alias gl "git log --oneline --graph"
alias gcm "git commit -m"

if command -q eza
    alias ls eza
    alias l "eza -al"
    alias ll "eza -l"
end

if command -q bat
    alias cat bat
end

alias sa "ssh-add -t 3600"
alias sat "ssh-add -t "
alias sad "ssh-add -d"

alias note "tmux split-window -h (cd ~/.notes && nvim (fzf))"

alias tree "ls -T"

abbr --add vim nvim

set fish_greeting ""

command -q zoxide; and zoxide init fish | source
command -q starship; and starship init fish | source

fish_add_path "$HOME/.local/bin" "$HOME/.cargo/bin"
test -f "$HOME/.cargo/env.fish"; and source "$HOME/.cargo/env.fish"

# bun
set --export BUN_INSTALL "$HOME/.bun"
test -d "$BUN_INSTALL/bin"; and fish_add_path "$BUN_INSTALL/bin"
