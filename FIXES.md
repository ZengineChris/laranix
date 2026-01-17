# Recent Fixes

## Issues Fixed

### 1. PHP-FPM Failing ✅
**Problem**: PHP-FPM was configured but not needed for Laravel's development server
**Solution**: Disabled PHP-FPM by setting `fpm.pools = {}`

Laravel's `php artisan serve` uses PHP's built-in web server, not FPM. FPM is only needed for production setups with Nginx/Caddy.

### 2. Vite Out of Memory ✅
**Problem**: Vite was running out of memory during development
**Solution**: Increased Node.js heap size to 4GB with `NODE_OPTIONS='--max-old-space-size=4096'`

### 3. PostgreSQL Permissions ✅
**Problem**: Database migrations failed with "permission denied for schema public"
**Solution**: Updated `initialScript` to grant schema-level permissions to `laranix` user

### 4. Process Robustness ✅
**Problem**: Processes would fail if Laravel wasn't installed yet
**Solution**: Added checks before starting Laravel and Vite processes

## Testing the Fixes

### Step 1: Stop devenv (if running)
Press `Ctrl+C` in the terminal running `devenv up`

### Step 2: Clean rebuild (if needed)
If you want a completely fresh start:
```bash
rm -rf .devenv/state/postgres
```

### Step 3: Restart services
```bash
devenv up
```

You should now see in the TUI:
- ✅ PostgreSQL - running
- ✅ Redis - running
- ✅ MailHog - running
- ✅ Meilisearch - running
- ✅ MinIO - running
- ✅ Laravel - running on port 8000
- ✅ Vite - running (no memory errors!)

**No more PHP-FPM errors!**

### Step 4: Run migrations (new terminal)
```bash
cd /home/chris/github.com/ZengineChris/laranix
just migrate
```

Should complete without permission errors!

### Step 5: Verify Laravel
Open browser to:
- http://localhost:8000 - Laravel welcome page
- http://localhost:8025 - MailHog UI

## What Changed in devenv.nix

```nix
# Before:
fpm.pools.web = {
  settings = { ... };
};

# After:
fpm.pools = {};  # Disabled - not needed for artisan serve
```

```nix
# Before:
vite.exec = "npm run dev";

# After:
vite.exec = "NODE_OPTIONS='--max-old-space-size=4096' npm run dev";
```

```nix
# Before:
initialScript = ''
  CREATE USER laranix WITH PASSWORD 'laranix' CREATEDB;
  GRANT ALL PRIVILEGES ON DATABASE laranix TO laranix;
'';

# After:
initialScript = ''
  CREATE USER laranix WITH PASSWORD 'laranix' CREATEDB;
  GRANT ALL PRIVILEGES ON DATABASE laranix TO laranix;

  \c laranix
  GRANT ALL ON SCHEMA public TO laranix;
  GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO laranix;
  ...
'';
```

## Performance Notes

- **Node Memory**: Set to 4GB for Vite. Adjust if needed:
  - For smaller projects: `--max-old-space-size=2048` (2GB)
  - For larger projects: `--max-old-space-size=8192` (8GB)

- **PHP Memory**: Set to 1GB in php.ini. Adjust in `devenv.nix` if needed:
  ```nix
  ini = ''
    memory_limit = 2G  # Increase if needed
  '';
  ```

## Troubleshooting

### Vite still crashes
Try increasing memory further:
```nix
vite.exec = "NODE_OPTIONS='--max-old-space-size=8192' npm run dev";
```

### PostgreSQL permission errors persist
Reset the database completely:
```bash
rm -rf .devenv/state/postgres
devenv up
just migrate
```

### Processes not starting
Check if Laravel is installed:
```bash
ls -la artisan bootstrap/app.php
```

If missing, reinstall:
```bash
just install
```

## Monitoring

### Check Process Status
In the devenv up TUI:
- `Ctrl+A` - Open menu
- Select a process to see logs
- `Ctrl+R` - Restart a process

### Check Service Status
In a new terminal:
```bash
just status
```

### View Laravel Logs
```bash
tail -f storage/logs/laravel.log
```

### View Vite Logs
The Vite process logs are visible in the devenv up TUI.
