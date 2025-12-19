# DevContainer Configuration

This directory contains your personal devcontainer configuration for development projects.

## Contents

- `devcontainer.json` - DevContainer configuration with custom settings
- `post-create.sh` - Setup script that runs after container creation
- `setup-devcontainer.sh` - Deployment script to copy configs to projects

## Features

Your devcontainer configuration includes:

- **Neovim v0.11.2** - Built from source for ARM64 stability
- **tree-sitter CLI** - Built from source with proper GLIBC support
- **Development tools** - ripgrep, git, xclip, etc.
- **Personal dotfiles** - Mounted from ~/workspace/container-dotfiles
- **Custom environment** - Optimized for Rails + JavaScript development

## Usage

### Deploy to a New Project

```bash
cd ~/workspace/container-dotfiles/devcontainer
./setup-devcontainer.sh /path/to/your/project
```

Example:
```bash
./setup-devcontainer.sh ~/workspace/my-new-project
```

This will copy `devcontainer.json` and `post-create.sh` to the target project's `.devcontainer/` directory.

### Update Existing Project

If you've made changes here and want to update an existing project:

```bash
./setup-devcontainer.sh ~/workspace/existing-project
```

This will overwrite the project's devcontainer files with your latest version.

## Maintenance

### Backing Up Changes

If you modify a project's devcontainer config and want to save those changes here:

```bash
# From the project directory
cp .devcontainer/devcontainer.json ~/workspace/container-dotfiles/devcontainer/
cp .devcontainer/post-create.sh ~/workspace/container-dotfiles/devcontainer/
```

### Version Control

These files are tracked in your container-dotfiles repository, so they're:
- Backed up
- Version controlled
- Portable across machines
- Recoverable if lost

## Customization

### Changing Neovim Version

Edit `post-create.sh` and change:
```bash
NVIM_VERSION="v0.11.2"
```

### Adding More Tools

Add installation commands to `post-create.sh` in the appropriate section.

### Project-Specific Settings

While these configs work as a base, you can customize them per-project:
1. Deploy using the setup script
2. Edit the project's `.devcontainer/` files
3. If you want to keep changes, copy them back here

## Troubleshooting

### Container Won't Start

Check:
- JSON syntax in `devcontainer.json`
- Executable permissions on `post-create.sh`
- Docker resources (memory, disk space)

### Build Takes Too Long

The first build takes ~10 minutes due to:
- Neovim compilation (~5 min)
- tree-sitter CLI compilation (~5 min)

Subsequent rebuilds should be faster due to Docker layer caching.

### Missing Dependencies

If a tool is missing, add it to `post-create.sh` in the "Install dependencies" section.
