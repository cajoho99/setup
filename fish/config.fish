alias j z

alias gst "git status"
alias gaa "git add --all"
alias ga. "git add ."
alias gds "git diff --staged"
alias gl "git log --oneline --graph"
alias gcm "git commit -m"

alias ls eza
alias l "eza -al"
alias ll "eza -l"

alias cat bat

alias sa "ssh-add -t 3600"
alias sat "ssh-add -t "
alias sad "ssh-add -d"

alias note "tmux split-window -h (cd ~/.notes && nvim (fzf))"

alias tree "ls -T"

abbr --add vim nvim

set fish_greeting ""

zoxide init fish | source
starship init fish | source


set --export --prepend PATH  "$HOME/.cargo/env"
set --export --prepend PATH "$HOME/.local/bin"
set --export --prepend PATH "$HOME/.zm/current"
set --export --prepend PATH "$HOME/EDF/dev/lynk/commercex/CMX_Sauron"

source "$HOME/.cargo/env.fish"

### MANAGED BY RANCHER DESKTOP START (DO NOT EDIT)
set --export --prepend PATH "/Users/carl.holmberg/.rd/bin"
### MANAGED BY RANCHER DESKTOP END (DO NOT EDIT)

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH
