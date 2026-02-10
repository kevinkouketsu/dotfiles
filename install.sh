#!/usr/bin/env bash
set -euo pipefail

OS="$(uname -s)"
echo "==> Setting up dotfiles on $OS..."

# ─── Install packages ────────────────────────────────────────────────────────
if [ "$OS" = "Darwin" ]; then
    # ── macOS: use Homebrew ──────────────────────────────────────────────────
    if ! command -v brew &>/dev/null; then
        echo "==> Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi

    echo "==> Installing tools via Homebrew..."
    brew install starship \
        zsh-autosuggestions \
        zsh-syntax-highlighting \
        fzf \
        zoxide \
        eza \
        bat \
        tldr

    echo "==> Installing Ghostty..."
    brew install --cask ghostty

    echo "==> Installing Nerd Font..."
    brew install --cask font-jetbrains-mono-nerd-font

elif [ "$OS" = "Linux" ]; then
    # ── Linux: detect package manager ────────────────────────────────────────
    if command -v apt &>/dev/null; then
        echo "==> Installing tools via apt..."
        sudo apt update
        sudo apt install -y zsh zsh-autosuggestions zsh-syntax-highlighting fzf bat

        # eza (not in older apt repos — use cargo or binary)
        if ! command -v eza &>/dev/null; then
            echo "==> Installing eza via cargo..."
            cargo install eza 2>/dev/null || echo "    Skipped eza (install Rust first: curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh)"
        fi

        # bat is named 'batcat' on Debian/Ubuntu
        if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
            mkdir -p ~/.local/bin
            ln -sf "$(which batcat)" ~/.local/bin/bat
        fi

    elif command -v dnf &>/dev/null; then
        echo "==> Installing tools via dnf..."
        sudo dnf install -y zsh zsh-autosuggestions zsh-syntax-highlighting fzf bat eza

    elif command -v pacman &>/dev/null; then
        echo "==> Installing tools via pacman..."
        sudo pacman -S --noconfirm zsh zsh-autosuggestions zsh-syntax-highlighting fzf bat eza zoxide starship
    fi

    # Tools not always in Linux repos — install via their official methods
    if ! command -v starship &>/dev/null; then
        echo "==> Installing Starship..."
        curl -sS https://starship.rs/install.sh | sh -s -- -y
    fi

    if ! command -v zoxide &>/dev/null; then
        echo "==> Installing zoxide..."
        curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
    fi

    # Nerd Font
    echo "==> Installing JetBrains Mono Nerd Font..."
    FONT_DIR="$HOME/.local/share/fonts"
    mkdir -p "$FONT_DIR"
    if [ ! -f "$FONT_DIR/JetBrainsMonoNerdFont-Regular.ttf" ]; then
        curl -fsSL -o /tmp/JetBrainsMono.zip \
            "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
        unzip -o /tmp/JetBrainsMono.zip -d "$FONT_DIR"
        fc-cache -fv
        rm /tmp/JetBrainsMono.zip
    fi

    # Ghostty on Linux (build from source or use package manager)
    if ! command -v ghostty &>/dev/null; then
        echo ""
        echo "    NOTE: Ghostty on Linux — install via your distro's package or build from source:"
        echo "    https://ghostty.org/docs/install/build"
    fi
fi

# ─── Determine dotfiles directory (where this script lives) ──────────────────
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ─── Symlink .zshrc ─────────────────────────────────────────────────────────
echo "==> Linking .zshrc..."
if [ -f "$HOME/.zshrc" ] && [ ! -L "$HOME/.zshrc" ]; then
    echo "    Backing up existing .zshrc to .zshrc.backup"
    mv "$HOME/.zshrc" "$HOME/.zshrc.backup"
fi
ln -sf "$DOTFILES_DIR/.zshrc" "$HOME/.zshrc"

# ─── Symlink starship.toml ──────────────────────────────────────────────────
echo "==> Linking starship.toml..."
mkdir -p "$HOME/.config"
ln -sf "$DOTFILES_DIR/starship.toml" "$HOME/.config/starship.toml"

# ─── Symlink Ghostty config ─────────────────────────────────────────────────
echo "==> Linking Ghostty config..."
mkdir -p "$HOME/.config/ghostty"
ln -sf "$DOTFILES_DIR/ghostty/config" "$HOME/.config/ghostty/config"

# ─── Set zsh as default shell (Linux only, macOS already uses zsh) ───────────
if [ "$OS" = "Linux" ] && [ "$SHELL" != "$(which zsh)" ]; then
    echo "==> Setting zsh as default shell..."
    chsh -s "$(which zsh)"
fi

echo ""
echo "==> Done! Restart your terminal (or open Ghostty) to see the changes."
echo "    Your old .zshrc was backed up to ~/.zshrc.backup (if it existed)."
