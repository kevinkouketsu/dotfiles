# ─── Path ────────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# ─── History ─────────────────────────────────────────────────────────────────
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt SHARE_HISTORY          # share history across sessions
setopt HIST_IGNORE_ALL_DUPS   # no duplicate entries
setopt HIST_REDUCE_BLANKS     # trim blanks
setopt HIST_VERIFY            # show command before executing from history
setopt INC_APPEND_HISTORY     # write to history immediately, not on exit

# ─── Completion ──────────────────────────────────────────────────────────────
autoload -Uz compinit
compinit
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'  # case-insensitive tab completion
zstyle ':completion:*' menu select                     # arrow-key driven menu
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ─── Key bindings ────────────────────────────────────────────────────────────
bindkey '^[[A' history-search-backward   # up arrow searches history
bindkey '^[[B' history-search-forward    # down arrow searches history

# ─── Plugins ─────────────────────────────────────────────────────────────────
# Autosuggestions (grey ghost text from history)
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=240'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# Syntax highlighting (green = valid command, red = invalid)
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# fzf integration (Ctrl+R for fuzzy history, Ctrl+T for file finder)
source <(fzf --zsh)

# zoxide (smart cd — use 'z' instead of 'cd')
eval "$(zoxide init zsh)"

# ─── Starship prompt ────────────────────────────────────────────────────────
eval "$(starship init zsh)"

# ─── Aliases ─────────────────────────────────────────────────────────────────
# Modern replacements
alias ls='eza --icons --group-directories-first'
alias ll='eza --icons --group-directories-first -la'
alias lt='eza --icons --group-directories-first --tree --level=2'
alias cat='bat --paging=never'

# Git shortcuts
alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias gp='git push'
alias gc='git commit'

# Convenience
alias ..='cd ..'
alias ...='cd ../..'
alias reload='source ~/.zshrc'
alias ip='curl -s ifconfig.me'
alias ports='lsof -i -P -n | grep LISTEN'
