# ─── Path ────────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"

# Add Homebrew to path (handles both macOS and Linux)
if [ -f /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -f /home/linuxbrew/.linuxbrew/bin/brew ]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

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
bindkey '^[[A' history-search-backward   # Up arrow searches history
bindkey '^[[B' history-search-forward    # Down arrow searches history
bindkey '^[[1;5C' forward-word           # Ctrl+Right → move one word forward
bindkey '^[[1;5D' backward-word          # Ctrl+Left  → move one word back
bindkey '^H' backward-kill-word          # Ctrl+Backspace → delete word back

# ─── Plugins ─────────────────────────────────────────────────────────────────
# Helper: source the first path that exists
_source_if_exists() {
    for f in "$@"; do
        [ -f "$f" ] && source "$f" && return
    done
}

# Autosuggestions (grey ghost text from history)
_source_if_exists \
    /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /home/linuxbrew/.linuxbrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
    /usr/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=240'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)

# Syntax highlighting (green = valid command, red = invalid)
_source_if_exists \
    /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /home/linuxbrew/.linuxbrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh \
    /usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# fzf integration (Ctrl+R for fuzzy history, Ctrl+T for file finder)
if command -v fzf &>/dev/null; then
    if fzf --zsh &>/dev/null 2>&1; then
        source <(fzf --zsh)
    else
        _source_if_exists \
            "$HOME/.fzf.zsh" \
            /usr/share/doc/fzf/examples/key-bindings.zsh
        _source_if_exists \
            /usr/share/doc/fzf/examples/completion.zsh
    fi
fi

# zoxide (smart cd — use 'z' instead of 'cd')
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh)"
fi

# ─── Starship prompt ────────────────────────────────────────────────────────
if command -v starship &>/dev/null; then
    eval "$(starship init zsh)"
fi

# ─── Aliases ─────────────────────────────────────────────────────────────────
# Modern replacements (only if installed)
if command -v eza &>/dev/null; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza --icons --group-directories-first -la'
    alias lt='eza --icons --group-directories-first --tree --level=2'
fi
if command -v bat &>/dev/null; then
    alias cat='bat --paging=never'
fi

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
