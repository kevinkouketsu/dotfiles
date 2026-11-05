# Bash config, meant for Git Bash on Windows (also works on Linux/macOS bash).
# Loaded from ~/.bashrc by install.sh; machine-specific tweaks go in ~/.bashrc.local.

# Only configure interactive shells
case $- in
    *i*) ;;
    *) return ;;
esac

# Directory this file lives in, resolved even when sourced from ~/.bashrc
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ─── Path ────────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"
# winget installs portable tools (starship, fzf, zoxide, eza, bat) as shims here
if command -v cygpath &>/dev/null && [ -n "$LOCALAPPDATA" ]; then
    _winget_links="$(cygpath -u "$LOCALAPPDATA")/Microsoft/WinGet/Links"
    case ":$PATH:" in
        *":$_winget_links:"*) ;;
        *) [ -d "$_winget_links" ] && export PATH="$_winget_links:$PATH" ;;
    esac
    unset _winget_links
fi

# ─── History ─────────────────────────────────────────────────────────────────
shopt -s histappend               # append instead of overwriting on exit
HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups  # skip duplicates and lines starting with a space
# After every command: write it to the file (-a) and read what other terminals wrote (-n)
case "$PROMPT_COMMAND" in
    *"history -a"*) ;;
    *) PROMPT_COMMAND="history -a; history -n${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac

# ─── Completion and key bindings ─────────────────────────────────────────────
bind 'set completion-ignore-case on'    # case-insensitive tab completion
bind 'set show-all-if-ambiguous on'     # list matches on first Tab
bind 'set colored-stats on'
bind '"\e[A": history-search-backward'  # Up arrow searches history by prefix
bind '"\e[B": history-search-forward'   # Down arrow searches history by prefix
bind '"\e[1;5C": forward-word'          # Ctrl+Right -> one word forward
bind '"\e[1;5D": backward-word'         # Ctrl+Left  -> one word back
bind '"\C-h": backward-kill-word'       # Ctrl+Backspace -> delete word back

# ─── Tools (each one only if installed) ──────────────────────────────────────
# fzf: Ctrl+R fuzzy history, Ctrl+T file finder
if command -v fzf &>/dev/null; then
    eval "$(fzf --bash 2>/dev/null)"
fi

# zoxide: smart cd, use `z` instead of `cd`
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init bash)"
fi

# Starship prompt. starship.exe is a native Windows binary, so it needs a
# Windows-style path (C:/...) rather than the MSYS one (/c/...).
if command -v starship &>/dev/null; then
    if command -v cygpath &>/dev/null; then
        export STARSHIP_CONFIG="$(cygpath -m "$DOTFILES_DIR")/starship.toml"
    else
        export STARSHIP_CONFIG="$DOTFILES_DIR/starship.toml"
    fi
    eval "$(starship init bash)"
fi

# ─── Aliases ─────────────────────────────────────────────────────────────────
if command -v eza &>/dev/null; then
    alias ls='eza --icons --group-directories-first'
    alias ll='eza --icons --group-directories-first -la'
    alias lt='eza --icons --group-directories-first --tree --level=2'
fi
if command -v bat &>/dev/null; then
    alias cat='bat --paging=never'
fi

alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate -20'
alias gp='git push'
alias gc='git commit'

alias ..='cd ..'
alias ...='cd ../..'
alias reload='source ~/.bashrc'
alias ip='curl -s ifconfig.me'
alias ports='netstat -ano | grep LISTEN'

# ─── Machine-specific overrides ──────────────────────────────────────────────
[ -f "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
