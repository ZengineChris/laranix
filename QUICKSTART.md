# Quick Start Guide

## What Just Happened

✅ **Step 1 Complete**: `nix flake update` created `flake.lock` with dependency versions
✅ **Step 2 In Progress**: `nix develop` is downloading and building packages

## Current Status

The first `nix develop` takes **2-5 minutes** because it's:
- Downloading PHP 8.2 with extensions
- Downloading PostgreSQL 16
- Downloading Node.js 20
- Downloading Redis, MailHog, Meilisearch, MinIO
- Building the devenv environment

**This only happens once!** Subsequent runs will be instant.

## What the Warning Means

```
warning: Git tree '/home/chris/github.com/ZengineChris/laranix' is dirty
```

This is **normal** - it just means you have uncommitted changes (the Nix config files).
You can ignore it or commit the files:

```bash
git add .
git commit -m "Add Nix flake development environment"
```

## Next Steps (After Build Completes)

### 1. Verify the Environment

Once `nix develop` finishes, you should see:
```
🚀 Laravel Development Environment

Services:
  PostgreSQL: 127.0.0.1:5432
  Redis:      127.0.0.1:6379
  MailHog:    http://127.0.0.1:8025 (Web UI)
  Meilisearch: http://127.0.0.1:7700
  MinIO:      http://127.0.0.1:9001 (Console)

  PHP:        8.2.x
  Node:       20.x.x

Databases: laranix, laranix_test
PostgreSQL User: laranix / laranix

Quick commands (run 'just' to see all):
  just install    - Install Laravel
  just dev        - Start dev server + Vite
  just test       - Run tests
```

You're now inside the Nix shell! Check available commands:
```bash
php --version      # Should show PHP 8.2
node --version     # Should show Node 20
just               # Show all available commands
```

### 2. Exit and Setup Direnv (Optional but Recommended)

Exit the Nix shell:
```bash
exit
```

Allow direnv to auto-activate the environment:
```bash
direnv allow
```

Now whenever you `cd` into this directory, the environment automatically activates!

### 3. Start Services

**Terminal 1** - Start all background services:
```bash
devenv up
```

This launches:
- PostgreSQL (database)
- Redis (cache/queues)
- MailHog (email testing)
- Meilisearch (search)
- MinIO (S3-compatible storage)

You'll see a **TUI (Text User Interface)** showing all services.

**TUI Controls**:
- `Ctrl+A` - Open menu
- `Ctrl+R` - Restart a service
- `Ctrl+C` - Stop all services

### 4. Install Laravel

**Terminal 2** (open a new terminal):
```bash
cd /home/chris/github.com/ZengineChris/laranix
# Environment auto-loads with direnv

just install
```

This will:
- Download and install Laravel 12
- Install PHP dependencies via Composer
- Install Node dependencies via NPM
- Create `.env` file
- Generate application key
- Run database migrations

**Note**: This will install Laravel **into the current directory**, so all these Nix config files will remain alongside Laravel's files.

### 5. Start Development Servers

```bash
just dev
```

This starts:
- Laravel development server at http://localhost:8000
- Vite for hot module reloading

### 6. Access Your Application

Open your browser to:
- **Laravel**: http://localhost:8000
- **MailHog** (email inbox): http://localhost:8025
- **Meilisearch**: http://localhost:7700
- **MinIO Console**: http://localhost:9001

Run `just urls` anytime to see all URLs.

## If Something Goes Wrong

### Build Fails or Hangs

```bash
# Cancel with Ctrl+C
# Try again
nix develop --show-trace
```

### Can't Find Commands

Make sure you're in the Nix shell:
```bash
# Either:
nix develop
# Or (with direnv):
cd /home/chris/github.com/ZengineChris/laranix
direnv allow
```

### PostgreSQL Won't Start

```bash
# Remove old data
rm -rf .devenv/state/postgres
# Restart
devenv up
```

### Port Conflicts

Check if something is already using the ports:
```bash
sudo lsof -i :5432  # PostgreSQL
sudo lsof -i :6379  # Redis
```

## Daily Workflow (After Initial Setup)

```bash
# Terminal 1: Start services
cd /home/chris/github.com/ZengineChris/laranix
devenv up

# Terminal 2: Start dev servers
just dev
```

## Common Commands

```bash
just                # List all commands
just dev            # Start Laravel + Vite
just test           # Run tests
just migrate        # Run migrations
just fresh          # Fresh database with seeding
just tinker         # Open Tinker REPL
just routes         # List routes
just psql           # Connect to PostgreSQL
just redis-cli      # Connect to Redis
just urls           # Show service URLs
just status         # Check service status
```

## Removing Laravel Later

If you want to start fresh:

```bash
# Keep Nix config, remove Laravel
git clean -fdx -e flake.nix -e flake.lock -e devenv.nix -e justfile -e .envrc -e .gitignore -e README.md -e QUICKSTART.md

# Then reinstall
just install
```

## Need Help?

1. Check `README.md` for detailed documentation
2. Run `just` to see available commands
3. Check service status: `just status`
4. View service URLs: `just urls`
