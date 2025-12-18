#!/bin/bash
# Container dotfiles installation script
# Installs container-optimized configurations for Ruby/Rails development

set -e

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/container-dotfiles}"
BACKUP_DIR="$HOME/.dotfiles_backup_$(date +%Y%m%d_%H%M%S)"

echo "🚀 Installing container dotfiles from $DOTFILES_DIR"

# Function to backup and link files
backup_and_link() {
  local source=$1
  local target=$2

  if [ -e "$target" ] && [ ! -L "$target" ]; then
    echo "📦 Backing up existing $target"
    mkdir -p "$BACKUP_DIR"
    mv "$target" "$BACKUP_DIR/"
  fi

  echo "🔗 Linking $source → $target"
  ln -sf "$source" "$target"
}

# Install shell configurations
echo ""
echo "📝 Installing shell configurations..."
backup_and_link "$DOTFILES_DIR/shell/.zshrc" "$HOME/.zshrc"
backup_and_link "$DOTFILES_DIR/shell/.p10k.zsh" "$HOME/.p10k.zsh"
backup_and_link "$DOTFILES_DIR/shell/.aliases" "$HOME/.aliases"

# Install Oh My Zsh if not present
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "📦 Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  echo "✅ Oh My Zsh already installed"
fi

# Install Powerlevel10k theme if not present
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
  echo "📦 Installing Powerlevel10k theme..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
else
  echo "✅ Powerlevel10k already installed"
fi

# Install git configurations
echo ""
echo "📝 Installing git configurations..."
backup_and_link "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"
backup_and_link "$DOTFILES_DIR/git/.gitignore_global" "$HOME/.gitignore_global"

# Configure git user
echo "🔧 Configuring git user..."
git config --global user.name "Nathan Wise"
git config --global user.email "nathan.wise@wealthbox.com"
echo "✅ Git configured for Nathan Wise <nathan.wise@wealthbox.com>"

# Install Ruby configurations
echo ""
echo "📝 Installing Ruby configurations..."
backup_and_link "$DOTFILES_DIR/ruby/.gemrc" "$HOME/.gemrc"
backup_and_link "$DOTFILES_DIR/ruby/.irbrc" "$HOME/.irbrc"

# Set ZSH as default shell if not already
if [ "$SHELL" != "$(which zsh)" ]; then
  echo "🐚 Setting zsh as default shell..."
  chsh -s $(which zsh) || echo "⚠️  Could not change default shell (might need root)"
fi

echo ""
echo "✅ Container dotfiles installed successfully!"
echo ""
if [ -d "$BACKUP_DIR" ]; then
  echo "📦 Your original dotfiles were backed up to: $BACKUP_DIR"
fi
echo ""
echo "🎉 Restart your shell or run: source ~/.zshrc"
