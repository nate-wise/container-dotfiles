#!/bin/bash
# Setup DevContainer Configuration
# Usage: ./setup-devcontainer.sh <target-project-directory>
#
# This script copies your personal devcontainer configuration to a project directory.
# It preserves your Neovim, tree-sitter, and custom environment setup.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check if target directory is provided
if [ -z "$1" ]; then
  echo -e "${RED}Error: Target directory not provided${NC}"
  echo ""
  echo "Usage: $0 <target-project-directory>"
  echo ""
  echo "Example:"
  echo "  $0 ~/workspace/my-project"
  echo "  $0 /path/to/project"
  exit 1
fi

TARGET_DIR="$1"

# Validate target directory exists
if [ ! -d "$TARGET_DIR" ]; then
  echo -e "${RED}Error: Target directory does not exist: $TARGET_DIR${NC}"
  exit 1
fi

# Create .devcontainer directory if it doesn't exist
DEVCONTAINER_DIR="$TARGET_DIR/.devcontainer"
if [ ! -d "$DEVCONTAINER_DIR" ]; then
  echo -e "${YELLOW}Creating .devcontainer directory...${NC}"
  mkdir -p "$DEVCONTAINER_DIR"
fi

# Copy devcontainer.json
echo -e "${GREEN}Copying devcontainer.json...${NC}"
cp "$SCRIPT_DIR/devcontainer.json" "$DEVCONTAINER_DIR/devcontainer.json"

# Copy post-create.sh
echo -e "${GREEN}Copying post-create.sh...${NC}"
cp "$SCRIPT_DIR/post-create.sh" "$DEVCONTAINER_DIR/post-create.sh"
chmod +x "$DEVCONTAINER_DIR/post-create.sh"

# Success message
echo ""
echo -e "${GREEN}✅ DevContainer configuration installed!${NC}"
echo ""
echo "Location: $DEVCONTAINER_DIR"
echo ""
echo "Files copied:"
echo "  - devcontainer.json"
echo "  - post-create.sh"
echo ""
echo "Next steps:"
echo "  1. Review the configuration files if needed"
echo "  2. Open the project in VS Code/Cursor"
echo "  3. Reopen in Container when prompted"
echo ""
