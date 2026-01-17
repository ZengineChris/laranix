# Development Workflow

## Current Setup

✅ **Auto-start with `devenv up`**:
- PostgreSQL
- Redis
- MailHog
- Meilisearch
- MinIO
- **Laravel** (http://localhost:8000)

⚠️ **Manual start** (recommended):
- **Vite** - Run separately to avoid memory issues

## Daily Workflow

### Option A: Without Vite (Recommended for Development)

**Terminal 1**: Start all services
```bash
cd /home/chris/github.com/ZengineChris/laranix
devenv up
```

This automatically starts:
- All background services (PostgreSQL, Redis, etc.)
- Laravel on http://localhost:8000

**That's it!** Laravel is running and usable without Vite.

**When you need Vite** (for frontend asset hot-reloading):

**Terminal 2**: Start Vite manually
```bash
just vite
```

Or to stop Vite anytime, just press `Ctrl+C` in Terminal 2.

### Option B: Full Stack with Vite

If you need both Laravel and Vite running together:

**Terminal 1**: Services only
```bash
devenv up
```

**Terminal 2**: Laravel + Vite together
```bash
just dev
```

This runs both with proper memory limits (512MB for Vite).

## Memory-Safe Commands

All commands now have memory limits to prevent RAM issues:

```bash
just vite    # Vite with 512MB limit
just build   # Production build with 1GB limit
just dev     # Laravel + Vite (512MB limit)
```

## Recommended Setup

For most development work:

1. **Start services once**:
   ```bash
   devenv up
   ```
   Leave this running all day.

2. **Use Laravel** at http://localhost:8000
   - Backend development works perfectly without Vite
   - Database, Redis, etc. all running

3. **Start Vite only when needed**:
   ```bash
   just vite
   ```
   Only when you're actively working on frontend/CSS.

## Why This Approach?

### Before (Problems):
- ❌ Vite auto-started and consumed 22GB+ RAM
- ❌ "V.map is not a function" errors
- ❌ System slowdown

### After (Solutions):
- ✅ Vite only runs when you need it
- ✅ Memory limited to 512MB (adjustable)
- ✅ Clean dependency installation
- ✅ Laravel always available on port 8000

## Memory Limits Explained

Default limits in `justfile`:
- **Vite dev**: 512MB (`--max-old-space-size=512`)
- **Build**: 1GB (`--max-old-space-size=1024`)

### Adjusting Memory Limits

If Vite still crashes with 512MB, you can increase it:

**Temporarily** (for one run):
```bash
NODE_OPTIONS='--max-old-space-size=1024' npm run dev
```

**Permanently** (edit `justfile`):
```just
vite:
    NODE_OPTIONS='--max-old-space-size=1024' npm run dev
```

Common values:
- `512` = 512MB (light projects)
- `1024` = 1GB (medium projects)
- `2048` = 2GB (large projects)

**Do NOT** set it higher than 4GB unless absolutely necessary.

## Troubleshooting

### Vite "V.map is not a function"

**Fixed!** This was caused by corrupted dependencies.

If it happens again:
```bash
rm -rf node_modules package-lock.json
npm install
just vite
```

### High Memory Usage

**Solution**: Don't auto-start Vite. Start manually only when needed:
```bash
just vite
```

Stop it when done with `Ctrl+C`.

### Laravel Not Responding

Check if services are running:
```bash
just status
```

Restart if needed:
```bash
# In devenv up terminal, press Ctrl+C, then:
devenv up
```

### Need to Restart Just Laravel

In the `devenv up` TUI:
1. Press `Ctrl+A` (menu)
2. Select `laravel` process
3. Press `Ctrl+R` (restart)

## Process Manager (TUI)

When you run `devenv up`, you get a TUI showing all processes:

**Controls**:
- `Ctrl+A` - Open menu / view process logs
- `Ctrl+R` - Restart selected process
- `Ctrl+C` - Stop all processes

**Processes shown**:
- postgres
- redis
- mailhog
- meilisearch
- minio
- **laravel** ← Your app!

## Quick Reference

```bash
# Start everything (services + Laravel)
devenv up

# New terminal - start Vite if needed
just vite

# New terminal - run artisan commands
just migrate
just tinker
just test

# New terminal - view all commands
just

# Check service status
just status

# View service URLs
just urls
```

## Production Build

When ready to deploy:

```bash
just build
```

This creates optimized production assets in `public/build/`.

## Summary

**Simplest workflow**:
1. `devenv up` (once, leave running)
2. Visit http://localhost:8000
3. `just vite` (only when working on frontend)

**That's it!** 🎉
