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

# Install dependencies FIRST (before applying our configs)
echo ""
echo "📦 Installing dependencies..."

# Install Oh My Zsh if not present
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "📦 Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  echo "✅ Oh My Zsh installed"
else
  echo "✅ Oh My Zsh already installed"
fi

# Install Powerlevel10k theme if not present
P10K_DIR="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
if [ ! -d "$P10K_DIR" ]; then
  echo "📦 Installing Powerlevel10k theme..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$P10K_DIR"
  echo "✅ Powerlevel10k installed"
else
  echo "✅ Powerlevel10k already installed"
fi

# NOW apply our configurations (overwriting defaults)
echo ""
echo "📝 Applying shell configurations..."
backup_and_link "$DOTFILES_DIR/shell/.zshrc" "$HOME/.zshrc"
backup_and_link "$DOTFILES_DIR/shell/.p10k.zsh" "$HOME/.p10k.zsh"
backup_and_link "$DOTFILES_DIR/shell/.aliases" "$HOME/.aliases"

# Install git configurations
echo ""
echo "📝 Installing git configurations..."

# Copy .gitconfig (not symlink) so we can modify it
if [ -e "$HOME/.gitconfig" ] && [ ! -L "$HOME/.gitconfig" ]; then
  echo "📦 Backing up existing $HOME/.gitconfig"
  mkdir -p "$BACKUP_DIR"
  mv "$HOME/.gitconfig" "$BACKUP_DIR/"
fi
echo "📄 Copying $DOTFILES_DIR/git/.gitconfig → $HOME/.gitconfig"
cp "$DOTFILES_DIR/git/.gitconfig" "$HOME/.gitconfig"

# Symlink .gitignore_global (read-only is fine)
backup_and_link "$DOTFILES_DIR/git/.gitignore_global" "$HOME/.gitignore_global"

# Configure git user (modifies the copied .gitconfig)
echo "🔧 Configuring git user..."
git config --global user.name "Nathan Wise"
git config --global user.email "nathan.wise@wealthbox.com"
echo "✅ Git configured for Nathan Wise <nathan.wise@wealthbox.com>"

# Install Ruby configurations
echo ""
echo "📝 Installing Ruby configurations..."
backup_and_link "$DOTFILES_DIR/ruby/.gemrc" "$HOME/.gemrc"
backup_and_link "$DOTFILES_DIR/ruby/.irbrc" "$HOME/.irbrc"

# Setup SSH
echo ""
echo "📝 Setting up SSH..."

# Create .ssh directory
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"

# Copy SSH keys from host mount
if [ -d "$HOME/.ssh-host" ]; then
  echo "📋 Copying SSH keys from host..."
  cp -r "$HOME/.ssh-host"/* "$HOME/.ssh/" 2>/dev/null || true
  chmod 600 "$HOME/.ssh/id_"* 2>/dev/null || true
  chmod 644 "$HOME/.ssh/"*.pub 2>/dev/null || true
  chmod 644 "$HOME/.ssh/known_hosts" 2>/dev/null || true
  echo "✅ SSH keys copied"
fi

# Install SSH config (container-optimized)
if [ -f "$DOTFILES_DIR/ssh/config" ]; then
  # Create sockets directory in tmp
  mkdir -p /tmp/.ssh-sockets
  chmod 700 /tmp/.ssh-sockets

  # Copy and modify config to use /tmp for sockets
  sed 's|~/.ssh/sockets|/tmp/.ssh-sockets|g' "$DOTFILES_DIR/ssh/config" > "$HOME/.ssh/config"
  chmod 600 "$HOME/.ssh/config"
  echo "✅ SSH config installed"
else
  echo "⚠️  No SSH config found in dotfiles"
fi

# Set ZSH as default shell if not already
if [ "$SHELL" != "$(which zsh)" ]; then
  echo "🐚 Setting zsh as default shell..."
  chsh -s $(which zsh) || echo "⚠️  Could not change default shell (might need root)"
fi

# Install LazyVim if not present
echo ""
echo "📝 Setting up LazyVim..."
# Check if LazyVim is already installed (look for init.lua)
if [ ! -f "$HOME/.config/nvim/init.lua" ]; then
  echo "📦 Installing LazyVim starter..."

  # Clone to temp location first
  TEMP_NVIM=$(mktemp -d)
  git clone https://github.com/LazyVim/starter "$TEMP_NVIM"
  rm -rf "$TEMP_NVIM/.git"

  # Copy to the mounted nvim directory
  cp -r "$TEMP_NVIM/"* ~/.config/nvim/
  rm -rf "$TEMP_NVIM"

  echo "✅ LazyVim starter installed"
  echo "   Config synced to ~/workspace/container-dotfiles/nvim (version controlled!)"
  echo "   Run 'nvim' to complete plugin installation"
else
  echo "✅ LazyVim already installed (init.lua found)"
fi

echo ""
echo "✅ Container dotfiles installed successfully!"
echo ""
if [ -d "$BACKUP_DIR" ]; then
  echo "📦 Your original dotfiles were backed up to: $BACKUP_DIR"
fi
echo ""
echo "🎉 Restart your shell or run: source ~/.zshrc"
