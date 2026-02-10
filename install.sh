#!/usr/bin/env bash
set -euo pipefail

echo "==> Setting up dotfiles..."

# ─── Install Homebrew if not present ─────────────────────────────────────────
if ! command -v brew &>/dev/null; then
    echo "==> Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    # Add brew to path for the rest of this script
    eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# ─── Install packages ───────────────────────────────────────────────────────
echo "==> Installing tools..."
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

echo ""
echo "==> Done! Restart your terminal (or open Ghostty) to see the changes."
echo "    Your old .zshrc was backed up to ~/.zshrc.backup (if it existed)."
