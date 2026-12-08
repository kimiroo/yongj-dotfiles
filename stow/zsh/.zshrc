# zsh, interactive shells. Plain zsh, no framework (no oh-my-zsh): completion, history, key bindings below,
# plugins from Fedora packages (zsh-autosuggestions, zsh-syntax-highlighting, fzf), prompt = Starship
# (stow/starship). Missing pieces are skipped, so this also works before they are installed.
# Module: stow/zsh (README.md there). Startup time: `time zsh -i -c exit`.

# ---------- history ----------
# in ~/.local/state (XDG), shared between open terminals, with timestamps
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
[[ -d ${HISTFILE:h} ]] || mkdir -p "${HISTFILE:h}"
HISTSIZE=50000
SAVEHIST=50000
setopt extended_history share_history hist_ignore_dups hist_ignore_space hist_reduce_blanks

setopt interactive_comments    # `# ...` after a command at the prompt is a comment
setopt no_beep

# ---------- keys (emacs style, like bash) ----------
bindkey -e
# Up/Down: history entries that start with what is typed so far
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search   '^[OA' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search '^[OB' down-line-or-beginning-search
# Home / End / Delete, Ctrl+Left/Right = word, Ctrl+Backspace / Ctrl+Delete = delete word
bindkey '^[[H' beginning-of-line '^[OH' beginning-of-line '^[[1~' beginning-of-line
bindkey '^[[F' end-of-line       '^[OF' end-of-line       '^[[4~' end-of-line
bindkey '^[[3~' delete-char
bindkey '^[[1;5D' backward-word '^[[1;5C' forward-word
bindkey '^H' backward-kill-word '^[[3;5~' kill-word
# a word stops at / . - _ (Ctrl+Backspace on a path removes one part, not all of it)
WORDCHARS=''

# ---------- completion ----------
# git and podman come with zsh / the podman package; pip, kubectl, helm, docker generate theirs (cached below)
ZCACHE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d $ZCACHE ]] || mkdir -p "$ZCACHE"
# completions installed by hand (yazi ...) live here
fpath=("${XDG_DATA_HOME:-$HOME/.local/share}/zsh/site-functions" $fpath)
autoload -Uz compinit
# full check (compaudit) at most once a day, otherwise trust the dump: -C is the fast path.
# (#q...) = glob qualifier "modified over 24 h ago": needs extended_glob, hence the function with local options
() {
  emulate -L zsh -o extended_glob
  if [[ ! -s $ZCACHE/zcompdump || -n $ZCACHE/zcompdump(#qN.mh+24) ]]; then
    compinit -d "$ZCACHE/zcompdump"
  else
    compinit -C -d "$ZCACHE/zcompdump"
  fi
}
zstyle ':completion:*' menu select                                  # Tab twice = pick from a list with arrows
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'   # ignore case, then partial words
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{8}-- %d --%f'
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$ZCACHE/compcache"

# CLIs that print their own zsh completion: run them at most once a day (each run forks the CLI), source the copy
_completion_cache() {
  setopt local_options extended_glob
  local file="$ZCACHE/$1"; shift
  if [[ ! -s $file || -n $file(#qN.mh+24) ]]; then "$@" >| "$file" 2>/dev/null; fi
  [[ -s $file ]] && source "$file"
}
(( $+commands[pip] ))     && _completion_cache pip.zsh     pip completion --zsh
(( $+commands[kubectl] )) && _completion_cache kubectl.zsh kubectl completion zsh
(( $+commands[helm] ))    && _completion_cache helm.zsh    helm completion zsh
(( $+commands[docker] ))  && _completion_cache docker.zsh  docker completion zsh
unfunction _completion_cache

# ---------- Python: venv on/off by folder ----------
# cd into a folder with .venv/ or venv/ (here or above, up to ~) -> activate it; leave it -> deactivate
_auto_venv() {
  emulate -L zsh
  local dir=$PWD venv=
  while true; do
    if [[ -f $dir/.venv/bin/activate ]]; then venv=$dir/.venv; break; fi
    if [[ -f $dir/venv/bin/activate ]]; then venv=$dir/venv; break; fi
    [[ $dir == / || $dir == $HOME ]] && break
    dir=${dir:h}
  done
  if [[ -n $venv ]]; then
    [[ $VIRTUAL_ENV != $venv ]] && source "$venv/bin/activate"
  elif [[ -n $VIRTUAL_ENV ]]; then
    (( $+functions[deactivate] )) && deactivate
  fi
}
autoload -Uz add-zsh-hook
add-zsh-hook chpwd _auto_venv
_auto_venv

# ---------- small things ----------
alias ls='ls --color=auto' ll='ls -lh' la='ls -lAh'
alias grep='grep --color=auto'
alias fetch='fastfetch'

# ---------- yazi (file manager, stow/yazi): `y` = open it, and on quit cd to the folder it was in ----------
if (( $+commands[yazi] )); then
  y() {
    local tmp="$(mktemp -t yazi-cwd.XXXXXX)" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [[ -n $cwd && $cwd != $PWD ]] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# ---------- fzf: Ctrl+R history search, Ctrl+T pick a file, Alt+C cd ----------
if [[ -r /usr/share/fzf/shell/key-bindings.zsh ]]; then
  source /usr/share/fzf/shell/key-bindings.zsh
elif (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# ---------- prompt: Starship (two lines: dir · git · venv / ❯ green or red) ----------
# Text consoles (Ctrl+Alt+F3 ...) can't draw the Nerd Font icons: plain ASCII config there
case $TERM in
  linux|dumb|vt100|vt220|ansi) export STARSHIP_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/starship-plain.toml" ;;
esac
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
else
  PROMPT='%F{cyan}%3~%f %(?.%F{green}.%F{red})❯%f '   # until Starship is installed
fi

# ---------- plugins (Fedora packages / Nix) ----------
# the first share/ dir that has the plugin: Fedora /usr/share, NixOS system packages, home-manager / nix profile
_plugin() {
  local d
  for d in /usr/share /run/current-system/sw/share /etc/profiles/per-user/$USER/share $HOME/.nix-profile/share; do
    [[ -r $d/$1/$1.zsh ]] && { source $d/$1/$1.zsh; return; }
  done
}
# grey suggestion from history while typing; → or End takes it
_plugin zsh-autosuggestions
# command colors; must be sourced last (it wraps every widget defined before it)
_plugin zsh-syntax-highlighting
unfunction _plugin

# ---------- fastfetch on start ----------
# only in a real terminal window (not `zsh -c ...`, not when output is piped); `NO_FASTFETCH=1 zsh` skips it
if [[ -t 1 && -z $ZSH_EXECUTION_STRING && -z $NO_FASTFETCH ]] && (( $+commands[fastfetch] )); then
  fastfetch
fi
