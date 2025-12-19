# DevContainer CLI Tools

Generic scripts for managing DevContainers via CLI across multiple projects.

## 📦 Installation

### 1. Add to your PATH

Add this line to your `~/.zshrc` on your **host machine** (Mac):

```bash
export PATH="$HOME/workspace/container-dotfiles/bin:$PATH"
```

### 2. Add Project Aliases

Copy the examples from `zshrc-aliases.example` to your `~/.zshrc`:

```bash
cat ~/workspace/container-dotfiles/bin/zshrc-aliases.example >> ~/.zshrc
```

Or manually add project-specific aliases:

```bash
# CRM Web
alias crm-up='dc-up ~/workspace/crm-web'
alias crm-shell='dc-shell ~/workspace/crm-web'
alias crm-exec='dc-exec ~/workspace/crm-web'
alias crm-down='dc-down ~/workspace/crm-web'
alias crm-rebuild='dc-rebuild ~/workspace/crm-web'
```

### 3. Reload your shell

```bash
source ~/.zshrc
```

## 🚀 Usage

### Generic Commands

These work with any project:

```bash
# Start a container
dc-up ~/workspace/crm-web

# Get a shell
dc-shell ~/workspace/crm-web

# Execute a command
dc-exec ~/workspace/crm-web bin/rspec

# Stop the container
dc-down ~/workspace/crm-web

# Rebuild from scratch
dc-rebuild ~/workspace/crm-web
```

### Project-Specific Aliases

Once you've added aliases, use them like this:

```bash
# Start CRM Web container
crm-up

# Get a shell in CRM Web
crm-shell

# Run RSpec tests
crm-rspec spec/models/user_spec.rb

# Open Rails console
crm-console

# Run Rubocop
crm-rubocop

# Rebuild CRM Web container
crm-rebuild

# Stop CRM Web container
crm-down
```

## 📋 Available Scripts

| Script | Description |
|--------|-------------|
| `dc-up` | Start a devcontainer |
| `dc-shell` | Open a shell in the container |
| `dc-exec` | Execute a command in the container |
| `dc-down` | Stop and remove the container |
| `dc-rebuild` | Rebuild container from scratch |

## 💡 Tips

### Quick Test Workflow

```bash
# Start container
crm-up

# Run specific test
crm-rspec spec/models/user_spec.rb

# Get a shell to debug
crm-shell

# When done
crm-down
```

### Working with Multiple Projects

```bash
# Start all your projects
crm-up
fa-up
another-project-up

# Work in each one
crm-shell    # Opens CRM Web shell
fa-shell     # Opens FA shell

# Clean up
crm-down
fa-down
```

### Running Commands Without a Shell

```bash
# Run tests without entering container
crm-rspec spec/models/

# Check Ruby version
crm-exec ruby --version

# Bundle install
crm-exec bundle install

# Database migrate
crm-exec bin/rails db:migrate
```

## 🐛 Troubleshooting

### Script not found
Make sure you've added the bin directory to your PATH and reloaded your shell.

### Container won't start
Check that:
1. Docker Desktop is running
2. External services are running (e.g., local-docker-datastore)
3. `.devcontainer/devcontainer.json` exists in the project

### Changes to devcontainer.json not taking effect
Use `dc-rebuild` or `<project>-rebuild` to rebuild the container from scratch.

## 🔄 Adding New Projects

For each new project, add aliases to your `~/.zshrc`:

```bash
# New Project Name
alias npn-up='dc-up ~/workspace/new-project-name'
alias npn-shell='dc-shell ~/workspace/new-project-name'
alias npn-exec='dc-exec ~/workspace/new-project-name'
alias npn-down='dc-down ~/workspace/new-project-name'
alias npn-rebuild='dc-rebuild ~/workspace/new-project-name'
alias npn-rspec='dc-exec ~/workspace/new-project-name bin/rspec'
```

Then reload: `source ~/.zshrc`
