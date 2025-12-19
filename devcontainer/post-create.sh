#!/bin/bash
# Post-create script for CRM Web Development devcontainer
# Installs container-dotfiles and sets up the development environment

set -e

echo "🚀 Running post-create setup..."
echo "Memory available: $(free -h | awk '/^Mem:/ {print $7}')"

# 1. Install ZSH
if ! command -v zsh &> /dev/null; then
  echo "📦 Installing ZSH..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get install -y --no-install-recommends zsh
  apt-get clean
  rm -rf /var/lib/apt/lists/*
  echo "✅ ZSH installed at $(which zsh)"
else
  echo "✅ ZSH already installed at $(which zsh)"
fi

# 2. Install container-dotfiles
echo ""
echo "📦 Installing container-dotfiles..."
if [ -d "$HOME/container-dotfiles" ]; then
  echo "📝 Running dotfiles installer..."
  bash "$HOME/container-dotfiles/install.sh"
else
  echo "⚠️  Warning: container-dotfiles not found at $HOME/container-dotfiles"
  echo "    Make sure it's mounted in devcontainer.json"
fi

# 3. Setup global gitignore from ~/.claude/.gitignore_global (if exists)
if [ -f ~/.claude/.gitignore_global ]; then
  echo ""
  echo "📝 Found additional gitignore from ~/.claude/.gitignore_global"
  echo "   Merging with container dotfiles gitignore..."
  cat ~/.claude/.gitignore_global >> ~/.gitignore_global
  echo "✅ Global gitignores merged"
fi

# 4. SSH permissions (read-only mount - permissions set on host)
if [ -d "$HOME/.ssh" ]; then
  echo "✅ SSH directory mounted from host (read-only)"
fi

# 5. Verify Ruby and Node from base image
echo ""
echo "📦 Verifying base image dependencies..."
if command -v ruby &> /dev/null; then
  echo "✅ Ruby $(ruby --version | awk '{print $2}')"
else
  echo "⚠️  Ruby not found in base image"
fi

if command -v node &> /dev/null; then
  echo "✅ Node $(node --version)"
else
  echo "⚠️  Node not found in base image"
fi

if command -v bundle &> /dev/null; then
  echo "✅ Bundler $(bundle --version | awk '{print $3}')"
else
  echo "⚠️  Bundler not found in base image"
fi

# 6. Install development tools
echo "📦 Installing development tools (neovim, ripgrep)..."

# Install dependencies
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y --no-install-recommends software-properties-common curl unzip tar gzip wget git xclip build-essential ripgrep

# Remove old neovim if present
apt-get remove -y neovim 2>/dev/null || true

# Build neovim v0.11.2 from source for LazyVim v15 compatibility
# Using stable nightly v0.11.2 instead of latest dev to avoid ARM64 crashes
NVIM_VERSION="v0.11.2"
echo "Building Neovim ${NVIM_VERSION} from source (this takes ~5 minutes)..."

# Install build dependencies
apt-get install -y --no-install-recommends \
  ninja-build gettext cmake unzip curl build-essential

# Download and build
cd /tmp
curl -L "https://github.com/neovim/neovim/archive/refs/tags/${NVIM_VERSION}.tar.gz" -o neovim.tar.gz
tar xzf neovim.tar.gz
cd "neovim-${NVIM_VERSION#v}"

# Build with release optimization
make CMAKE_BUILD_TYPE=Release CMAKE_INSTALL_PREFIX=/usr/local -j$(nproc)
make install

# Clean up build files
cd /
rm -rf /tmp/neovim*

echo "✅ Neovim ${NVIM_VERSION} built and installed"

# Install tree-sitter CLI for nvim-treesitter parser compilation
# Build from source to match container's GLIBC 2.35
echo "Installing tree-sitter CLI from source..."

# Install build dependencies for tree-sitter
apt-get install -y --no-install-recommends clang libclang-dev

# Install Rust/Cargo if not present
if ! command -v cargo &> /dev/null; then
  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --quiet
  source "$HOME/.cargo/env"
fi

# Build and install tree-sitter CLI
cargo install tree-sitter-cli

# Add cargo bin to PATH for future sessions
echo 'export PATH="$HOME/.cargo/bin:$PATH"' >> ~/.zshrc
export PATH="$HOME/.cargo/bin:$PATH"

# Verify installation
tree-sitter --version
echo "✅ tree-sitter CLI installed"

# Clean up to free memory
apt-get clean
rm -rf /var/lib/apt/lists/*

# Verify version
nvim --version | head -n 1
echo "✅ Neovim installed with clipboard support (xclip)"

# AWS CLI is now installed via devcontainer feature

echo ""
echo "✅ Post-create setup complete!"
echo "🎉 Your devcontainer is ready!"
echo ""
echo "📝 Next steps:"
echo "   1. Reload your terminal or run: source ~/.zshrc"
echo "   2. Check your environment with: ruby --version && bundle --version"
echo "   3. Run tests with: bin/rspec"
