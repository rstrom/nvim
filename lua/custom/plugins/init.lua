-- You can add your own plugins here or in other files in this directory!
--  I promise not to create any merge conflicts in this directory :)
--
-- See the kickstart.nvim README for more information
return {
  { 'rebelot/kanagawa.nvim', lazy = false, priority = 1000 },
  { 'catppuccin/nvim', name = 'catppuccin', lazy = false, priority = 1000 },
  { 'EdenEast/nightfox.nvim', lazy = false, priority = 1000 },
  
  -- More vibrant/poppy themes without excessive pink
  { 'folke/tokyonight.nvim', lazy = false, priority = 1000 }, -- neon colors
  { 'sainnhe/sonokai', lazy = false, priority = 1000 }, -- vibrant without pink
  { 'sainnhe/edge', lazy = false, priority = 1000 }, -- high contrast neon
  { 'projekt0n/github-nvim-theme', lazy = false, priority = 1000 }, -- github dark dimmed is poppy
  
  -- Auto-import support
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'L3MON4D3/LuaSnip',
    },
    config = function()
      local cmp = require('cmp')
      local luasnip = require('luasnip')
      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        sources = {{ name = 'nvim_lsp' }},
        mapping = cmp.mapping.preset.insert({
          ['<CR>'] = cmp.mapping.confirm({ 
            behavior = cmp.ConfirmBehavior.Replace,
            select = true  -- Changed to true to accept selected item
          }),
          ['<Tab>'] = cmp.mapping.select_next_item(),
          ['<S-Tab>'] = cmp.mapping.select_prev_item(),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
        }),
      })
    end,
  },

  -- TypeScript import sorting
  {
    'jose-elias-alvarez/typescript.nvim',
    ft = { 'typescript', 'typescriptreact', 'javascript', 'javascriptreact' },
    config = function()
      vim.keymap.set('n', '<leader>oi', function()
        vim.lsp.buf.code_action({
          apply = true,
          context = { only = { 'source.organizeImports' } }
        })
      end, { desc = '[O]rganize [I]mports' })
    end,
  },

  -- Colorscheme persistence
  {
    'zaldih/themery.nvim',
    config = function()
      -- Get all available colorschemes
      local all_themes = vim.fn.getcompletion('', 'color')
      require('themery').setup({
        themes = all_themes,
        livePreview = true,
      })
      vim.keymap.set('n', '<leader>st', ':Themery<CR>', { desc = '[S]elect [T]heme with persistence' })
    end,
  },

  -- Formatting with project config support
  {
    'stevearc/conform.nvim',
    config = function()
      require('conform').setup({
        formatters_by_ft = {
          javascript = { 'prettier' },
          typescript = { 'prettier' },
          javascriptreact = { 'prettier' },
          typescriptreact = { 'prettier' },
          json = { 'prettier' },
          html = { 'prettier' },
          css = { 'prettier' },
          markdown = { 'prettier' },
        },
        formatters = {
          prettier = {
            -- This ensures prettier uses project config files
            cwd = require('conform.util').root_file({
              '.prettierrc',
              '.prettierrc.json',
              '.prettierrc.js',
              'prettier.config.js',
              'package.json',
            }),
          },
        },
        format_on_save = {
          timeout_ms = 500,
          lsp_fallback = true,
        },
      })
      
      -- Override the format keybinding to use conform
      vim.keymap.set('n', '<leader>f', function()
        require('conform').format({ async = true, lsp_fallback = true })
      end, { desc = '[F]ormat buffer' })
    end,
  },

  -- Session management
  {
    'folke/persistence.nvim',
    event = 'BufReadPre',
    opts = {},
    keys = {
      { '<leader>qs', function() require('persistence').load() end, desc = 'Restore Session' },
      { '<leader>ql', function() require('persistence').load({ last = true }) end, desc = 'Restore Last Session' },
      { '<leader>qd', function() require('persistence').stop() end, desc = "Don't Save Current Session" },
    },
  },

  -- Simple Zen Mode for markdown writing with line numbers
  {
    'folke/zen-mode.nvim',
    cmd = 'ZenMode',
    config = function()
      -- Global to track buffer for zen mode restore
      vim.g.zen_mode_buf = nil
      require('zen-mode').setup({
        window = {
          backdrop = 0.95,
          width = 120,
          height = 1,
          options = {
            signcolumn = "no",
            number = true,  -- Keep line numbers
            relativenumber = false,
            cursorline = false,
            cursorcolumn = false,
            foldcolumn = "0",
            list = false,
            wrap = true,       -- Enable line wrapping
            linebreak = true,  -- Wrap on words, not chars
            breakindent = true, -- Maintain indentation on wrapped lines
          },
        },
        plugins = {
          options = {
            enabled = true,
            ruler = false,
            showcmd = false,
            laststatus = 0,
          },
          gitsigns = { enabled = false },
          tmux = { enabled = false },
        },
        on_open = function()
          vim.o.mouse = "a"
        end,
        on_close = function()
          vim.o.mouse = "a"
          local buf = vim.g.zen_mode_buf
          if buf and vim.api.nvim_buf_is_valid(buf) then
            vim.defer_fn(function()
              vim.api.nvim_set_current_buf(buf)
            end, 10)
          end
        end,
      })
      -- Custom toggle that tracks current buffer
      vim.keymap.set('n', '<leader>z', function()
        vim.g.zen_mode_buf = vim.api.nvim_get_current_buf()
        vim.cmd('ZenMode')
      end, { desc = 'Toggle [Z]en Mode' })
    end,
  },

  -- Keep cursor centered while writing
  {
    'joshuadanpeterson/typewriter.nvim',
    config = function()
      require('typewriter').setup({
        enable_with_zen_mode = true,
        keep_cursor_position = true,
      })
    end,
    keys = {
      { '<leader>zt', function() require('typewriter.commands').toggle_typewriter_mode() end, desc = '[Z]en [T]ypewriter Toggle' },
    },
  },
}
