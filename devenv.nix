{ pkgs, lib, config, ... }:

{
  # Package installation
  packages = with pkgs; [
    git
    just
    jq

    # PHP Language Servers
    phpactor          # Comprehensive PHP LSP with refactoring, goto definition, etc.
    php82Packages.psalm

    # PHP Formatters
    php82Packages.php-cs-fixer  # Alternative formatter (Pint is included with Laravel)
  ];

  # PHP 8.2 with all Laravel-required extensions
  languages.php = {
    enable = true;
    version = "8.2";

    extensions = [ "redis" "xdebug" "pgsql" "pdo_pgsql" ];

    # Disable FPM - we use 'php artisan serve' instead
    fpm.pools = {};

    ini = ''
      memory_limit = 1G
      upload_max_filesize = 128M
      post_max_size = 128M
      max_execution_time = 300

      ; Xdebug configuration for debugging
      xdebug.mode=debug,develop
      xdebug.client_host=127.0.0.1
      xdebug.client_port=9003
      xdebug.start_with_request=trigger
      xdebug.idekey=VSCODE
      xdebug.log=/tmp/xdebug.log
    '';
  };

  # Node.js 22 (latest LTS) for Vite
  languages.javascript = {
    enable = true;
    package = pkgs.nodejs_22;
    npm.enable = true;
  };

  # PostgreSQL Service
  services.postgres = {
    enable = true;
    package = pkgs.postgresql_16;
    initialDatabases = [
      { name = "laranix"; }
      { name = "laranix_test"; }
    ];
    initialScript = ''
      CREATE USER laranix WITH PASSWORD 'laranix' CREATEDB;
      GRANT ALL PRIVILEGES ON DATABASE laranix TO laranix;
      GRANT ALL PRIVILEGES ON DATABASE laranix_test TO laranix;

      -- Grant schema permissions
      \c laranix
      GRANT ALL ON SCHEMA public TO laranix;
      GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO laranix;
      GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO laranix;
      ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO laranix;
      ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO laranix;

      \c laranix_test
      GRANT ALL ON SCHEMA public TO laranix;
      GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO laranix;
      GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO laranix;
      ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO laranix;
      ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO laranix;
    '';
    listen_addresses = "127.0.0.1";
    settings = {
      max_connections = 100;
      shared_buffers = "128MB";
    };
  };

  # Redis Service
  services.redis = {
    enable = true;
  };

  # MailHog - Email testing
  services.mailhog = {
    enable = true;
  };

  # Meilisearch - Search engine
  services.meilisearch = {
    enable = true;
  };

  # MinIO - S3-compatible storage
  services.minio = {
    enable = true;
    accessKey = "minioadmin";
    secretKey = "minioadmin";
  };

  # Environment variables
  env = {
    # Database
    DB_CONNECTION = "pgsql";
    DB_HOST = "127.0.0.1";
    DB_PORT = "5432";
    DB_DATABASE = "laranix";
    DB_USERNAME = "laranix";
    DB_PASSWORD = "laranix";

    # Redis
    REDIS_HOST = "127.0.0.1";
    REDIS_PORT = "6379";

    # Mail (MailHog)
    MAIL_MAILER = "smtp";
    MAIL_HOST = "127.0.0.1";
    MAIL_PORT = "1025";

    # Meilisearch
    MEILISEARCH_HOST = "http://127.0.0.1:7700";

    # MinIO (S3-compatible)
    AWS_ACCESS_KEY_ID = "minioadmin";
    AWS_SECRET_ACCESS_KEY = "minioadmin";
    AWS_DEFAULT_REGION = "us-east-1";
    AWS_BUCKET = "laranix";
    AWS_ENDPOINT = "http://127.0.0.1:9000";
    AWS_USE_PATH_STYLE_ENDPOINT = "true";

    # Laravel
    APP_ENV = "local";
    APP_DEBUG = "true";
  };

  # Shell initialization
  enterShell = ''
    echo "🚀 Laravel Development Environment"
    echo ""
    echo "Services:"
    echo "  PostgreSQL: 127.0.0.1:5432"
    echo "  Redis:      127.0.0.1:6379"
    echo "  MailHog:    http://127.0.0.1:8025 (Web UI)"
    echo "  Meilisearch: http://127.0.0.1:7700"
    echo "  MinIO:      http://127.0.0.1:9001 (Console)"
    echo ""
    echo "  PHP:        ${lib.getVersion config.languages.php.package}"
    echo "  Node:       ${lib.getVersion config.languages.javascript.package}"
    echo ""
    echo "Databases: laranix, laranix_test"
    echo "PostgreSQL User: laranix / laranix"
    echo ""
    echo "Quick commands (run 'just' to see all):"
    echo "  just install    - Install Laravel"
    echo "  just dev        - Start dev server + Vite"
    echo "  just test       - Run tests"
    echo ""

    # Create Laravel directories if they don't exist
    mkdir -p storage/framework/{cache,sessions,views}
    mkdir -p storage/logs
    mkdir -p bootstrap/cache

    # Set proper permissions
    chmod -R 775 storage bootstrap/cache 2>/dev/null || true
  '';

  # Scripts for common operations
  scripts = {
    artisan.exec = "php artisan $@";
    tinker.exec = "php artisan tinker";
    migrate.exec = "php artisan migrate";
    test.exec = "php artisan test";
  };

  # Process management - auto-start Laravel and Vite with devenv up
  processes = {
    # Only start Laravel if artisan exists (i.e., Laravel is installed)
    laravel.exec = ''
      if [ -f artisan ]; then
        php artisan serve
      else
        echo "Laravel not installed yet. Run 'just install' first."
        sleep infinity
      fi
    '';

    # Auto-start Vite (no memory limit)
    vite.exec = ''
      if [ -d node_modules ]; then
        npm run dev
      else
        echo "Node modules not installed yet. Run 'npm install' first."
        sleep infinity
      fi
    '';
  };
}
