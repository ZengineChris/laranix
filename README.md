# Laranix - Laravel Development Environment with Nix

A complete, isolated Nix flake-based development environment for Laravel. All services and data are stored locally in the project directory for instant project switching.

## Features

✅ Complete Isolation - All dependencies and data stored per-project
✅ Fast Switching - Change projects instantly, no conflicts
✅ Reproducible - Same environment on any machine with Nix
✅ Easy to Use - Simple `just` commands for all operations
✅ Full Stack - PHP, PostgreSQL, Redis, MailHog, Meilisearch, MinIO
✅ Developer Tools - Xdebug, PHPUnit, Laravel Pint
✅ Auto-Activation - Direnv loads environment on `cd`
✅ Process Management - TUI for monitoring all services

## Services Included

- **PHP 8.2** with Xdebug, all Laravel-required extensions
- **PostgreSQL 16** with `laranix` and `laranix_test` databases
- **Redis** for caching and queues
- **MailHog** for email testing (Web UI at http://localhost:8025)
- **Meilisearch** for full-text search (http://localhost:7700)
- **MinIO** for S3-compatible storage (Console at http://localhost:9001)
- **Node.js 20** with NPM for Vite

## Prerequisites

### 1. Install Nix (if not already installed)

**Recommended: Determinate Nix Installer** (enables flakes automatically):
```bash
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install
```

**Alternative: Official Nix installer**:
```bash
sh <(curl -L https://nixos.org/nix/install) --daemon

# Then enable flakes in ~/.config/nix/nix.conf:
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
sudo systemctl restart nix-daemon  # on multi-user installs
```

### 2. Install Direnv (recommended for auto-activation)

```bash
# On Arch Linux:
sudo pacman -S direnv

# On Ubuntu/Debian:
sudo apt install direnv

# Or with Nix:
nix-env -i direnv
```

**Add to your shell** (add to `~/.bashrc` or `~/.zshrc`):
```bash
eval "$(direnv hook bash)"  # or 'zsh' for zsh
```

Then reload your shell:
```bash
source ~/.bashrc  # or ~/.zshrc
```

## Quick Start (Fresh Laravel Installation)

### 1. Lock Dependencies

```bash
cd /home/chris/github.com/ZengineChris/laranix
nix flake update
```

This creates `flake.lock` with pinned dependency versions.

**Note**: The `devenv-root.txt` file is automatically created/updated by `.envrc`. If you're not using direnv, make sure this file exists with your project path before running `nix develop`.

### 2. Enter Development Environment

```bash
nix develop
```

First run takes 2-5 minutes to download dependencies. Subsequent runs are instant.

### 3. Allow Direnv (for auto-activation)

```bash
direnv allow
```

Now the environment activates automatically when you `cd` into the directory.

### 4. Start All Services

In one terminal:
```bash
devenv up
```

This launches PostgreSQL, Redis, MailHog, Meilisearch, and MinIO with a TUI (process-compose).

**TUI Controls**:
- `Ctrl+A` - Access menu
- `Ctrl+R` - Restart individual service
- `Ctrl+C` - Stop all services

### 5. Install Laravel

In another terminal:
```bash
cd /home/chris/github.com/ZengineChris/laranix
# Environment auto-activates with direnv
just install
```

This will:
- Install Laravel 12 via Composer
- Run `composer install` and `npm install`
- Create `.env` from `.env.example`
- Generate application key
- Run database migrations

### 6. Start Development Servers

```bash
just dev
```

This starts:
- Laravel dev server at http://localhost:8000
- Vite for hot module reloading

### 7. Access Your Application

- **Laravel App**: http://localhost:8000
- **MailHog UI**: http://localhost:8025 (view captured emails)
- **Meilisearch**: http://localhost:7700
- **MinIO Console**: http://localhost:9001

Run `just urls` to see all service URLs.

## Adding to Existing Laravel Project

If you already have a Laravel project and want to add Nix:

### 1. Add Nix Files

The following files are already in this repository:
- `flake.nix` - Nix flake definition
- `devenv.nix` - Main configuration
- `justfile` - Command shortcuts
- `.envrc` - Direnv auto-activation
- `.gitignore` - Already updated with Nix entries

### 2. Initialize

```bash
nix flake update
```

### 3. Enter Environment

```bash
nix develop
direnv allow
```

### 4. Setup Laravel Dependencies

```bash
just setup
```

This runs:
- `composer install`
- `npm install`
- Creates `.env` from `.env.example`
- Generates app key
- Runs migrations

### 5. Start Services

```bash
devenv up
```

### 6. Start Development

```bash
just dev
```

## Daily Development Workflow

```bash
cd /home/chris/github.com/ZengineChris/laranix
# Environment auto-activates via direnv

# Terminal 1: Start services
devenv up

# Terminal 2: Start dev servers
just dev
```

## Available Commands

Run `just` to see all available commands:

```bash
just                    # Show all commands

# Development
just dev                # Start Laravel + Vite
just serve              # Start only Laravel
just vite               # Start only Vite
just build              # Build production assets

# Database
just migrate            # Run migrations
just fresh              # Fresh DB with seeding
just db-reset           # Fresh migrations only
just db-dump            # Backup database
just psql               # Connect to PostgreSQL CLI

# Testing
just test               # Run all tests
just test-file FILE     # Run specific test file
just coverage           # Run with coverage

# Laravel Utilities
just tinker             # Open Tinker REPL
just routes             # List all routes
just info               # Show Laravel info
just clear              # Clear all caches
just optimize           # Optimize for production

# Code Generation
just make-controller NAME
just make-model NAME
just make-migration NAME

# Queue Operations
just queue-work
just queue-listen

# Service Access
just redis-cli
just urls               # Show all service URLs
just status             # Check service status
```

## Database Configuration

The `.env` file is automatically configured with:

```env
DB_CONNECTION=pgsql
DB_HOST=127.0.0.1
DB_PORT=5432
DB_DATABASE=laranix
DB_USERNAME=laranix
DB_PASSWORD=laranix
```

Two databases are created:
- `laranix` - Main development database
- `laranix_test` - Testing database (used automatically by Laravel tests)

## Debugging with Xdebug (Neovim)

### Using vim-vdebug (easiest)

1. Install vim-vdebug plugin in Neovim
2. Set breakpoint: Press `F10` on the desired line
3. Start listener: Press `F5` in Neovim
4. Trigger Xdebug:

```bash
XDEBUG_TRIGGER=1 php artisan serve
# or
XDEBUG_TRIGGER=1 just test
# or
XDEBUG_TRIGGER=1 php artisan migrate
```

**Debugger Controls**:
- `F5` - Start/continue
- `F2` - Step over
- `F3` - Step into
- `F4` - Step out
- `F6` - Stop debugging

### Using nvim-dap (more powerful)

See the full plan file for detailed nvim-dap configuration.

## Using Additional Services

### MailHog - Email Testing

All emails sent by Laravel are automatically captured:

```php
Mail::to('user@example.com')->send(new WelcomeEmail());
// View at http://localhost:8025
```

### Meilisearch - Full-Text Search

```bash
composer require laravel/scout
php artisan vendor:publish --provider="Laravel\Scout\ScoutServiceProvider"
# Configure in config/scout.php
```

### MinIO - S3-Compatible Storage

Environment variables are already configured. Just use:

```php
Storage::disk('s3')->put('file.txt', 'Contents');
```

## Switching Projects

```bash
cd /other/laravel/project
# Previous environment automatically deactivated
# New project's environment automatically activated
# All state remains isolated per-project
```

Each project maintains its own:
- Database files in `.devenv/state/postgres/`
- Redis data in `.devenv/state/redis/`
- Service configurations
- Dependencies

## Troubleshooting

### Nix not found

```bash
# Check if Nix is installed
ls -la /nix

# Re-source shell
source ~/.bashrc  # or ~/.zshrc
```

### Experimental features not enabled

```bash
mkdir -p ~/.config/nix
echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
sudo systemctl restart nix-daemon
```

### PostgreSQL won't start

```bash
# Remove corrupted data
rm -rf .devenv/state/postgres
# Restart
devenv up
```

### Permission denied on storage/

```bash
chmod -R 775 storage bootstrap/cache
```

### Direnv not activating

```bash
# Add to ~/.bashrc or ~/.zshrc:
eval "$(direnv hook bash)"  # or zsh

# Reload shell
source ~/.bashrc

# Allow in project
direnv allow
```

### Services not running

```bash
# Check status
just status

# Start services
devenv up
```

## Customization

### Adding Custom Just Commands

Edit `justfile`:

```just
# Open project in Neovim
edit:
    nvim .

# View logs
logs:
    tail -f storage/logs/laravel.log
```

### Adding More PHP Extensions

Edit `devenv.nix`:

```nix
languages.php = {
  extensions = [
    "redis"
    "xdebug"
    "pgsql"
    "imagick"     # Add image processing
  ];
};
```

### Local Overrides

Create `devenv.local.nix` (gitignored):

```nix
{ pkgs, ... }:
{
  # Add personal tools
  packages = with pkgs; [ neovim ripgrep ];
}
```

## Project Structure

```
.
├── .devenv/              # Auto-created, gitignored
│   └── state/            # All service data
├── flake.nix             # Nix flake definition
├── devenv.nix            # Main configuration
├── justfile              # Command shortcuts
├── .envrc                # Direnv activation
└── .gitignore            # Git ignore rules
```

## Benefits

- **No Global Conflicts** - Each project has isolated dependencies
- **Version Control** - Configuration is code
- **Team Collaboration** - Same environment for all developers
- **Fast Onboarding** - `nix develop` and ready to code
- **Clean Teardown** - Delete `.devenv/` to remove all data
- **Multi-Project** - Work on multiple Laravel versions simultaneously
- **No Docker Overhead** - Native performance

## License

This development environment configuration is open source.
