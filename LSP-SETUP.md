# PHP & Laravel LSP Setup for Neovim

## What's Included

✅ **Laravel Pint** - Official Laravel code formatter (included with Laravel)
✅ **php-cs-fixer** - Alternative PHP formatter (available via Nix)

✅ **phpactor** - Comprehensive PHP Language Server with:
- Go to definition/references
- Auto-completion
- Refactoring tools
- Class generation
- Laravel support

✅ **psalm** - Static analysis with LSP support:
- Type checking
- Bug detection
- Laravel-specific analysis

## Quick Setup

The LSP servers are already available in your Nix environment!

```bash
# Verify installation
phpactor --version
psalm --version
```

## Neovim Configuration

### Using nvim-lspconfig

Add this to your Neovim config (e.g., `~/.config/nvim/lua/lsp.lua`):

```lua
-- PHP LSP Setup
local lspconfig = require('lspconfig')

-- Phpactor (recommended for Laravel)
lspconfig.phpactor.setup({
  on_attach = on_attach,  -- Your on_attach function
  capabilities = capabilities,  -- Your capabilities
  init_options = {
    ["language_server_phpstan.enabled"] = false,
    ["language_server_psalm.enabled"] = false,
  },
  root_dir = function(fname)
    return lspconfig.util.root_pattern('composer.json', '.git')(fname)
  end,
})

-- Psalm (optional, for static analysis)
lspconfig.psalm.setup({
  on_attach = on_attach,
  capabilities = capabilities,
  root_dir = function(fname)
    return lspconfig.util.root_pattern('psalm.xml', 'psalm.xml.dist', '.git')(fname)
  end,
})
```

### Using lazy.nvim

Add to your plugins:

```lua
{
  'neovim/nvim-lspconfig',
  dependencies = {
    'williamboman/mason.nvim',
    'williamboman/mason-lspconfig.nvim',
  },
  config = function()
    local lspconfig = require('lspconfig')

    -- Phpactor
    lspconfig.phpactor.setup({
      cmd = { 'phpactor', 'language-server' },
      filetypes = { 'php' },
    })

    -- Psalm (optional)
    lspconfig.psalm.setup({
      cmd = { 'psalm', '--language-server' },
      filetypes = { 'php' },
    })
  end,
}
```

## Laravel-Specific Tools

### 1. Install Laravel IDE Helper (Recommended)

This generates helper files for better autocomplete:

```bash
composer require --dev barryvdh/laravel-ide-helper
```

Generate helpers:

```bash
php artisan ide-helper:generate
php artisan ide-helper:models
php artisan ide-helper:meta
```

Add to `.gitignore`:
```gitignore
_ide_helper.php
_ide_helper_models.php
.phpstorm.meta.php
```

### 2. Install Psalm with Laravel Plugin

```bash
composer require --dev psalm/plugin-laravel
```

Initialize psalm:

```bash
psalm --init
```

This creates `psalm.xml`. Update it:

```xml
<?xml version="1.0"?>
<psalm
    errorLevel="4"
    resolveFromConfigFile="true"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xmlns="https://getpsalm.org/schema/config"
    xsi:schemaLocation="https://getpsalm.org/schema/config vendor/vimeo/psalm/config.xsd"
>
    <projectFiles>
        <directory name="app" />
        <directory name="routes" />
        <ignoreFiles>
            <directory name="vendor" />
        </ignoreFiles>
    </projectFiles>
    <plugins>
        <pluginClass class="Psalm\LaravelPlugin\Plugin"/>
    </plugins>
</psalm>
```

### 3. Install PHPStan with Laravel (Alternative to Psalm)

```bash
composer require --dev nunomaduro/larastan
```

Create `phpstan.neon`:

```neon
includes:
    - vendor/nunomaduro/larastan/extension.neon

parameters:
    paths:
        - app
        - routes

    level: 5

    ignoreErrors:
        - '#PHPDoc tag @var#'

    excludePaths:
        - ./*/*/FileToBeExcluded.php

    checkMissingIterableValueType: false
```

Run analysis:

```bash
./vendor/bin/phpstan analyse
```

## Neovim Keybindings (Example)

Add these to your Neovim config:

```lua
-- LSP keybindings (add to on_attach function)
local function on_attach(client, bufnr)
  local opts = { buffer = bufnr, noremap = true, silent = true }

  vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
  vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
  vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
  vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
  vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
  vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
  vim.keymap.set('n', '<leader>f', function()
    vim.lsp.buf.format({ async = true })
  end, opts)
end
```

## Auto-completion Setup

### Using nvim-cmp

```lua
{
  'hrsh7th/nvim-cmp',
  dependencies = {
    'hrsh7th/cmp-nvim-lsp',
    'hrsh7th/cmp-buffer',
    'hrsh7th/cmp-path',
    'L3MON4D3/LuaSnip',
    'saadparwaiz1/cmp_luasnip',
  },
  config = function()
    local cmp = require('cmp')

    cmp.setup({
      snippet = {
        expand = function(args)
          require('luasnip').lsp_expand(args.body)
        end,
      },
      mapping = cmp.mapping.preset.insert({
        ['<C-d>'] = cmp.mapping.scroll_docs(-4),
        ['<C-f>'] = cmp.mapping.scroll_docs(4),
        ['<C-Space>'] = cmp.mapping.complete(),
        ['<CR>'] = cmp.mapping.confirm({ select = true }),
      }),
      sources = cmp.config.sources({
        { name = 'nvim_lsp' },
        { name = 'luasnip' },
      }, {
        { name = 'buffer' },
      }),
    })
  end,
}
```

## Just Commands for LSP Tools

Add these to your `justfile`:

```just
# Run Psalm static analysis
psalm:
    ./vendor/bin/psalm

# Run PHPStan static analysis
phpstan:
    ./vendor/bin/phpstan analyse

# Generate IDE helper files
ide-helpers:
    php artisan ide-helper:generate
    php artisan ide-helper:models --nowrite
    php artisan ide-helper:meta

# Fix code style with Pint
fix:
    ./vendor/bin/pint
```

## Verification

After setting up:

1. **Open a PHP file** in Neovim
2. **Check LSP status**: `:LspInfo`
3. **Test features**:
   - `gd` - Go to definition on a class/method
   - `K` - Hover documentation
   - `gr` - Find references
   - `<leader>ca` - Code actions

## Troubleshooting

### LSP not starting

Check if servers are available:
```bash
which phpactor
which psalm
```

Check LSP logs in Neovim:
```vim
:LspLog
```

### Phpactor not finding Laravel classes

Make sure you're in a Laravel project with `composer.json`:
```bash
# Generate autoload files
composer dump-autoload
```

### Psalm errors

Initialize psalm if not done:
```bash
psalm --init
psalm --set-baseline=psalm-baseline.xml
```

## Performance Tips

1. **Index vendor directory**: Phpactor indexes vendor/ for better completion
2. **Exclude storage/**: Add to `.phpactorignore`:
   ```
   storage/
   bootstrap/cache/
   node_modules/
   ```

3. **Lazy load LSP**: Only start when opening PHP files

## Laravel-Specific Features

With phpactor and ide-helper installed, you get:

✅ **Facade completion**: `Cache::`
✅ **Model properties**: Auto-complete model attributes
✅ **Route helpers**: `route('name')`
✅ **Config values**: `config('app.name')`
✅ **Translation keys**: `__('messages.welcome')`
✅ **View completion**: `view('welcome')`

## Recommended Neovim Plugins for Laravel

```lua
-- Additional helpful plugins
{
  'adalessa/laravel.nvim',  -- Laravel-specific commands and utilities
  dependencies = {
    'nvim-telescope/telescope.nvim',
  },
  cmd = { 'Artisan', 'Laravel' },
  config = true,
}

{
  'ccaglak/namespace.nvim',  -- Auto PHP namespace insertion
  config = function()
    require('namespace').setup()
  end,
}

{
  'phpactor/phpactor',  -- Phpactor integration
  ft = 'php',
  build = 'composer install --no-dev -o',
}
```

## Formatting Setup

### Option 1: Using conform.nvim (Recommended)

This is the most flexible approach for Neovim formatting:

```lua
{
  'stevearc/conform.nvim',
  event = { 'BufWritePre' },
  cmd = { 'ConformInfo' },
  keys = {
    {
      '<leader>f',
      function()
        require('conform').format({ async = true, lsp_fallback = true })
      end,
      mode = '',
      desc = 'Format buffer',
    },
  },
  opts = {
    formatters_by_ft = {
      php = { 'pint', 'php_cs_fixer' },  -- Pint first, fallback to php-cs-fixer
      blade = { 'blade-formatter' },
    },
    format_on_save = {
      timeout_ms = 3000,
      lsp_fallback = true,
    },
    formatters = {
      pint = {
        command = './vendor/bin/pint',
        args = { '$FILENAME' },
        stdin = false,
      },
    },
  },
}
```

### Option 2: Using null-ls / none-ls

```lua
{
  'nvimtools/none-ls.nvim',  -- or 'jose-elias-alvarez/null-ls.nvim'
  dependencies = { 'nvim-lua/plenary.nvim' },
  config = function()
    local null_ls = require('null-ls')

    null_ls.setup({
      sources = {
        -- Laravel Pint formatter
        null_ls.builtins.formatting.pint.with({
          command = './vendor/bin/pint',
        }),

        -- Alternative: php-cs-fixer (available via Nix)
        null_ls.builtins.formatting.phpcsfixer.with({
          command = 'php-cs-fixer',
        }),

        -- Blade formatter (optional)
        null_ls.builtins.formatting.blade_formatter,
      },
    })
  end,
}
```

### Option 3: Simple Format on Save (No Plugin)

Add to your Neovim config:

```lua
-- Auto-format PHP files on save using Pint
vim.api.nvim_create_autocmd('BufWritePost', {
  pattern = '*.php',
  callback = function()
    local file = vim.fn.expand('%:p')
    vim.fn.jobstart({ './vendor/bin/pint', file }, {
      on_exit = function()
        vim.cmd('checktime')  -- Reload buffer
      end,
    })
  end,
})
```

### Option 4: Format via LSP (phpactor)

Phpactor doesn't have built-in formatting, but you can integrate Pint:

```lua
-- Add to your on_attach function
local function on_attach(client, bufnr)
  -- ... other keybindings ...

  -- Format with Pint
  vim.keymap.set('n', '<leader>f', function()
    vim.cmd('!./vendor/bin/pint %')
    vim.cmd('e')  -- Reload buffer
  end, { buffer = bufnr, desc = 'Format with Pint' })
end
```

## Format Keybindings

Add these to your Neovim config:

```lua
-- Format current file with Pint
vim.keymap.set('n', '<leader>f', ':!./vendor/bin/pint %<CR>:e<CR>', { desc = 'Format PHP file' })

-- Format entire project
vim.keymap.set('n', '<leader>F', ':!./vendor/bin/pint<CR>', { desc = 'Format all PHP files' })
```

## Pint Configuration

Laravel Pint uses sensible defaults, but you can customize it.

Create `pint.json` in your project root:

```json
{
    "preset": "laravel",
    "rules": {
        "array_syntax": {
            "syntax": "short"
        },
        "ordered_imports": {
            "sort_algorithm": "alpha"
        },
        "no_unused_imports": true,
        "not_operator_with_successor_space": true,
        "trailing_comma_in_multiline": true,
        "phpdoc_scalar": true,
        "unary_operator_spaces": true,
        "binary_operator_spaces": true,
        "blank_line_before_statement": {
            "statements": ["break", "continue", "declare", "return", "throw", "try"]
        },
        "phpdoc_single_line_var_spacing": true,
        "phpdoc_var_without_name": true,
        "class_attributes_separation": {
            "elements": {
                "method": "one"
            }
        },
        "method_argument_space": {
            "on_multiline": "ensure_fully_multiline",
            "keep_multiple_spaces_after_comma": true
        },
        "single_trait_insert_per_statement": true
    }
}
```

## Blade Formatting

For Blade templates, install blade-formatter:

```bash
npm install -g blade-formatter
```

Add to conform.nvim or null-ls:

```lua
-- conform.nvim
formatters_by_ft = {
  blade = { 'blade-formatter' },
}

-- null-ls
null_ls.builtins.formatting.blade_formatter
```

## Complete Example: conform.nvim + LSP

Here's a complete setup with formatting:

```lua
return {
  -- LSP Config
  {
    'neovim/nvim-lspconfig',
    config = function()
      local lspconfig = require('lspconfig')

      lspconfig.phpactor.setup({
        cmd = { 'phpactor', 'language-server' },
        filetypes = { 'php' },
        on_attach = function(client, bufnr)
          local opts = { buffer = bufnr }
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
          vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
          vim.keymap.set('n', '<leader>ca', vim.lsp.buf.code_action, opts)
        end,
      })
    end,
  },

  -- Formatting
  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd = { 'ConformInfo' },
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format({ async = true })
        end,
        desc = 'Format buffer',
      },
    },
    opts = {
      formatters_by_ft = {
        php = { 'pint' },
        blade = { 'blade-formatter' },
        javascript = { 'prettier' },
        css = { 'prettier' },
        json = { 'prettier' },
      },
      format_on_save = {
        timeout_ms = 3000,
        lsp_fallback = true,
      },
      formatters = {
        pint = {
          command = './vendor/bin/pint',
          args = { '$FILENAME' },
          stdin = false,
        },
      },
    },
  },
}
```

## Just Commands for Formatting

These are already in your `justfile`:

```bash
# Format all PHP files
just format

# Or manually:
./vendor/bin/pint

# Format specific file:
./vendor/bin/pint app/Models/User.php

# Format with verbose output:
./vendor/bin/pint -v

# Test formatting (don't actually change files):
./vendor/bin/pint --test
```

## Verify Formatting Works

1. Open a PHP file in Neovim
2. Make some messy formatting (wrong indentation, etc.)
3. Press `<leader>f` or save the file
4. Code should be formatted!

## Troubleshooting Formatting

### Pint not found

Make sure you're in a Laravel project:
```bash
ls -la vendor/bin/pint
```

If missing:
```bash
composer require laravel/pint --dev
```

### Format on save not working

Check conform.nvim status:
```vim
:ConformInfo
```

### php-cs-fixer not found

It's available via Nix. Check:
```bash
which php-cs-fixer
```

## Summary

You now have:
- ✅ **phpactor** - Full LSP with Laravel support
- ✅ **psalm** - Static analysis
- ✅ **Laravel Pint** - Code formatting (included with Laravel)
- ✅ **php-cs-fixer** - Alternative formatter (via Nix)
- ✅ IDE helpers (when installed via composer)
- ✅ Auto-completion
- ✅ Go to definition
- ✅ Refactoring tools
- ✅ Type checking
- ✅ Format on save

Install the Composer packages:
```bash
just ide-helpers
```

And configure your Neovim with the examples above! 🚀
