return {
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',
      { 'j-hui/fidget.nvim', opts = {} },
      { 'folke/lazydev.nvim', ft = 'lua', opts = {} },
    },
    config = function()
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')
          map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')
          map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')
          map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')
          map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
          map('K', vim.lsp.buf.hover, 'Hover Documentation')
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method 'textDocument/documentHighlight' then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })
            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buffer = event2.buf }
              end,
            })
          end

          if client and client:supports_method 'textDocument/inlayHint' then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
            end, '[T]oggle Inlay [H]ints')
          end
        end,
      })

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = require('blink.cmp').get_lsp_capabilities(capabilities)

      -- TypeScript 7+ ships its own language server (`tsc --lsp`); repos on older versions keep ts_ls.
      local ts7_cache = {}
      local function has_ts7(root)
        if ts7_cache[root] == nil then
          local bin = vim.fs.joinpath(root, 'node_modules/.bin/tsc')
          local version = vim.fn.executable(bin) == 1 and vim.version.parse(vim.system({ bin, '--version' }, { text = true }):wait().stdout or '')
          ts7_cache[root] = version and version.major >= 7 or false
        end
        return ts7_cache[root]
      end
      -- Attach `name` only in repos whose TypeScript 7 status equals `want_ts7`, so exactly one of ts_ls/tsc runs.
      local function ts_root_dir(name, want_ts7)
        local default = vim.lsp.config[name].root_dir
        return function(bufnr, on_dir)
          local lockfiles = { 'package-lock.json', 'yarn.lock', 'pnpm-lock.yaml', 'bun.lockb', 'bun.lock' }
          local root = vim.fs.root(bufnr, { lockfiles, { '.git' } }) or vim.fn.getcwd()
          if has_ts7(root) == want_ts7 then
            default(bufnr, on_dir)
          end
        end
      end

      local servers = {
        clangd = {},
        gopls = {
          cmd = { 'gopls' },
          filetypes = { 'go', 'gomod', 'gowork', 'gotmpl' },
          settings = {
            gopls = {
              completeUnimported = true,
              usePlaceholders = true,
              analyses = {
                unusedparams = true,
                shadow = true,
              },
              staticcheck = true,
            },
          },
        },
        ts_ls = { root_dir = ts_root_dir('ts_ls', false) },
        eslint = {},
        intelephense = {},
        terraformls = {},
        lua_ls = {
          filetypes = { 'lua' },
          settings = {
            Lua = {
              completion = { callSnippet = 'Replace' },
            },
          },
        },
      }

      local extra_tools = { 'stylua', 'prettierd', 'tflint', 'goimports', 'markdownlint' }
      local ensure_installed = vim.tbl_keys(servers)
      vim.list_extend(ensure_installed, extra_tools)
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      require('mason-lspconfig').setup { automatic_enable = { exclude = { 'tflint' } } }

      for server_name, server in pairs(servers) do
        server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
        vim.lsp.config(server_name, server)
        vim.lsp.enable(server_name)
      end

      -- Not in `servers`: the binary comes from the repo's node_modules, not from Mason.
      vim.lsp.config('tsc', {
        capabilities = capabilities,
        root_dir = ts_root_dir('tsc', true),
        -- has_ts7 already proved this binary exists; lspconfig's own lookup falls back to `tsc` on PATH here.
        cmd = function(dispatchers, config)
          return vim.lsp.rpc.start({ vim.fs.joinpath(config.root_dir, 'node_modules/.bin/tsc'), '--lsp', '--stdio' }, dispatchers)
        end,
      })
      vim.lsp.enable 'tsc'

      -- Lint diagnostics in repos with a biome.json; the binary comes from the repo's node_modules.
      vim.lsp.config('biome', { capabilities = capabilities })
      vim.lsp.enable 'biome'

      -- Same for repos with an oxlint config. lspconfig's own root_dir starts the server even without one.
      vim.lsp.config('oxlint', {
        capabilities = capabilities,
        root_dir = function(bufnr, on_dir)
          local root = vim.fs.root(bufnr, { '.oxlintrc.json', '.oxlintrc.jsonc', 'oxlint.config.ts' })
          if root then
            on_dir(root)
          end
        end,
      })
      vim.lsp.enable 'oxlint'

      -- SourceKit-LSP comes from the Swift toolchain, outside Mason.
      vim.lsp.config('sourcekit', {
        capabilities = capabilities,
        filetypes = { 'swift' },
      })
      vim.lsp.enable 'sourcekit'
    end,
  },
}
