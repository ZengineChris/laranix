# Show available commands
default:
    @just --list

# Install fresh Laravel project
install:
    composer create-project laravel/laravel:^12.0 .
    @just setup

# Setup Laravel after clone
setup:
    composer install
    npm install
    cp .env.example .env || true
    php artisan key:generate
    @just migrate
    @echo "✅ Laravel setup complete!"

# Database operations
migrate:
    php artisan migrate

fresh:
    php artisan migrate:fresh --seed

db-reset:
    php artisan migrate:fresh

db-seed:
    php artisan db:seed

# Development servers
dev:
    #!/usr/bin/env bash
    trap 'kill 0' EXIT
    php artisan serve &
    npm run dev &
    wait

serve:
    php artisan serve

vite:
    npm run dev

build:
    npm run build

# Testing
test:
    php artisan test

test-file FILE:
    php artisan test {{FILE}}

coverage:
    php artisan test --coverage

# Laravel utilities
tinker:
    php artisan tinker

routes:
    php artisan route:list

info:
    php artisan about

# Cache operations
clear:
    php artisan cache:clear
    php artisan config:clear
    php artisan route:clear
    php artisan view:clear

optimize:
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache

# Code generation
make-controller NAME:
    php artisan make:controller {{NAME}}

make-model NAME:
    php artisan make:model {{NAME}} -m

make-migration NAME:
    php artisan make:migration {{NAME}}

# Queue operations
queue-work:
    php artisan queue:work

queue-listen:
    php artisan queue:listen

# Dependency management
composer-install:
    composer install

npm-install:
    npm install

update:
    composer update
    npm update

# Code quality
format:
    ./vendor/bin/pint

analyse:
    ./vendor/bin/phpstan analyse || echo "Install phpstan: composer require --dev phpstan/phpstan"

quality: format analyse test

# Database CLI access
psql:
    psql -h 127.0.0.1 -U laranix laranix

redis-cli:
    redis-cli

# Database backup/restore
db-dump:
    pg_dump -h 127.0.0.1 -U laranix laranix > backup-$(date +%Y%m%d-%H%M%S).sql

db-import FILE:
    psql -h 127.0.0.1 -U laranix laranix < {{FILE}}

# Service URLs
urls:
    @echo "Laravel:      http://localhost:8000"
    @echo "MailHog:      http://localhost:8025"
    @echo "Meilisearch:  http://localhost:7700"
    @echo "MinIO Console: http://localhost:9001"
    @echo "MinIO API:    http://localhost:9000"

# Service status
status:
    @echo "PostgreSQL:"
    @pg_isready -h 127.0.0.1 || echo "Not running"
    @echo ""
    @echo "Redis:"
    @redis-cli ping || echo "Not running"
    @echo ""
    @php artisan --version
