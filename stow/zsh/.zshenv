# zsh: read by every zsh (also scripts). Keep it to environment only; the interactive setup is ~/.zshrc.
# Module: stow/zsh (README.md there).

# ~/.local/bin first (starship, own scripts); `typeset -U` drops duplicates
typeset -U path
path=("$HOME/.local/bin" "$HOME/bin" $path)

export EDITOR="nvim"
export VISUAL="nvim"
