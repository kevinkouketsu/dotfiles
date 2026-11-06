# Bash config, meant for Git Bash on Windows (also works on Linux/macOS bash).
# Loaded from ~/.bashrc by install.sh; machine-specific tweaks go in ~/.bashrc.local.
#
# Performance note: on Git Bash every external command or $(...) costs tens of
# milliseconds, so this file avoids forking where bash builtins can do the job
# and caches the output of tool init commands.

# Only configure interactive shells
case $- in
    *i*) ;;
    *) return ;;
esac

# Directory this file lives in, resolved without forking when sourced by absolute path
case "${BASH_SOURCE[0]}" in
    /*) DOTFILES_DIR="${BASH_SOURCE[0]%/*}" ;;
    *)  DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" ;;
esac

# ─── Path ────────────────────────────────────────────────────────────────────
export PATH="$HOME/.local/bin:$PATH"
# winget installs portable tools (starship, fzf, zoxide, eza, bat) as shims here.
# Convert C:\Users\x\AppData\Local to /c/Users/x/AppData/Local in pure bash.
_la="${LOCALAPPDATA//\\//}"
if [[ "$_la" =~ ^([A-Za-z]):(.*)$ ]]; then
    _winget_links="/${BASH_REMATCH[1],,}${BASH_REMATCH[2]}/Microsoft/WinGet/Links"
    case ":$PATH:" in
        *":$_winget_links:"*) ;;
        *) [ -d "$_winget_links" ] && export PATH="$_winget_links:$PATH" ;;
    esac
fi
unset _la _winget_links

# ─── History ─────────────────────────────────────────────────────────────────
shopt -s histappend               # append instead of overwriting on exit
HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups  # skip duplicates and lines starting with a space
# After every command: write it to the file (-a) and read what other terminals wrote (-n)
# (Skipped on reload: Starship already took the old PROMPT_COMMAND into its own hook,
# and putting anything before starship_precmd would hide the exit status from it.)
case "$PROMPT_COMMAND" in
    *"history -a"*|*starship_precmd*) ;;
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

# ─── Cached tool init ────────────────────────────────────────────────────────
# `eval "$(tool init bash)"` runs the tool on every shell start. Instead the
# output is generated once, stored in the cache dir, and sourced from there.
# It is regenerated when the tool binary is newer than the cache. Delete the
# cache dir to force regeneration (e.g. after editing a patch below).
_DOTFILES_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles"
_DOTFILES_CACHE_VERSION=1

# Usage: _dotfiles_init <name> <tool> <init args...>
_dotfiles_init() {
    local name="$1" tool="$2"; shift 2
    hash "$tool" 2>/dev/null || return 0     # not installed; also fills BASH_CMDS
    local bin="${BASH_CMDS[$tool]}"
    local cache="$_DOTFILES_CACHE/$name-v$_DOTFILES_CACHE_VERSION.sh"
    if ! [[ -s "$cache" && "$cache" -nt "$bin" ]]; then
        mkdir -p "$_DOTFILES_CACHE"
        "$tool" "$@" > "$cache.tmp" 2>/dev/null && mv -f "$cache.tmp" "$cache"
        # Starship measures command duration by spawning `starship time` twice per
        # command. Replace those with bash's own clock (same unit: ms since epoch).
        if [ "$name" = starship ] && [ -s "$cache" ]; then
            sed -E \
                -e "s|\\\$\\('[^']*' time\\)|\$(( \${EPOCHREALTIME/./} / 1000 ))|g" \
                -e "s|'[^']*' time\$|echo \$(( \${EPOCHREALTIME/./} / 1000 ))|" \
                "$cache" > "$cache.tmp" && bash -n "$cache.tmp" 2>/dev/null \
                && mv -f "$cache.tmp" "$cache"
        fi
        # zoxide 0.10 on Git Bash passes the literal text "\builtin pwd -L" to cygpath
        # (so it never sees the real directory) and forks twice on every prompt.
        # Use $PWD instead; MSYS converts it to a Windows path when calling zoxide.exe.
        if [ "$name" = zoxide ] && [ -s "$cache" ]; then
            sed -e 's|pwd_tmp="\$(__zoxide_pwd)"|pwd_tmp="$PWD"|' \
                "$cache" > "$cache.tmp" && bash -n "$cache.tmp" 2>/dev/null \
                && mv -f "$cache.tmp" "$cache"
        fi
    fi
    [ -s "$cache" ] && . "$cache"
}

# fzf: Ctrl+R fuzzy history, Ctrl+T file finder
_dotfiles_init fzf fzf --bash

# zoxide: smart cd, use `z` instead of `cd`.
# Its hook runs through Starship's saved PROMPT_COMMAND, so zoxide's "hook not found
# in PROMPT_COMMAND" warning is a false alarm here.
export _ZO_DOCTOR=0
_dotfiles_init zoxide zoxide init bash

# Starship prompt. starship.exe is a native Windows binary, so it needs a
# Windows-style path (C:/...) rather than the MSYS one (/c/...).
if hash starship 2>/dev/null; then
    case "$OSTYPE" in
        msys*|cygwin*) _starship_toml=starship.windows.toml ;;
        *)             _starship_toml=starship.toml ;;
    esac
    if [[ "$DOTFILES_DIR" =~ ^/([A-Za-z])/(.*)$ ]]; then
        export STARSHIP_CONFIG="${BASH_REMATCH[1]}:/${BASH_REMATCH[2]}/$_starship_toml"
    else
        export STARSHIP_CONFIG="$DOTFILES_DIR/$_starship_toml"
    fi
    unset _starship_toml
    _dotfiles_init starship starship init bash --print-full-init
fi
unset -f _dotfiles_init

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
