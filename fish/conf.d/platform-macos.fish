# macOS-only paths. fish automatically loads files in conf.d.
if test (uname) = Darwin
    fish_add_path /opt/homebrew/bin /opt/homebrew/sbin
    fish_add_path "$HOME/.rd/bin"
    fish_add_path "$HOME/.zm/current"
    fish_add_path "$HOME/EDF/dev/lynk/commercex/CMX_Sauron"
end
