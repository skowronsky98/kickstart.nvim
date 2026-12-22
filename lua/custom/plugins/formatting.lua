return {
  {
    'stevearc/conform.nvim',
    lazy = false,
    keys = {
      {
        '<leader>f',
        function() require('conform').format { async = true, lsp_format = 'fallback' } end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = true,
      format_on_save = function(bufnr)
        local disable_filetypes = {
          c = true, cpp = true,
          javascript = true, typescript = true,
          javascriptreact = true, typescriptreact = true,
          json = true, yaml = true,
        }
        if disable_filetypes[vim.bo[bufnr].filetype] then
          return nil
        end
        return { timeout_ms = 3000, lsp_format = 'fallback' }
      end,
      formatters_by_ft = {
        lua = { 'stylua' },
        c = { 'clang_format' },
        cpp = { 'clang_format' },
        javascript = { 'biome-check', 'bun_fmt', 'prettierd' },
        typescript = { 'biome-check', 'bun_fmt', 'prettierd' },
        javascriptreact = { 'biome-check', 'bun_fmt', 'prettierd' },
        typescriptreact = { 'biome-check', 'bun_fmt', 'prettierd' },
        json = { 'biome-check', 'bun_fmt', 'prettierd' },
        html = { 'prettierd', 'prettier' },
        mjml = { 'prettierd', 'prettier' },
        css = { 'prettierd', 'prettier' },
        markdown = { 'prettierd', 'prettier' },
        yaml = { 'prettierd', 'prettier' },
        go = { 'goimports' },
        terraform = { 'terraform_fmt' },
        tf = { 'terraform_fmt' },
      },
      formatters = {
        -- Only in repos with a biome.json; everywhere else the next formatter in the list runs.
        ['biome-check'] = { require_cwd = true },
        -- Only in repos with a bun.lock; everywhere else the next formatter in the list runs.
        bun_fmt = {
          command = 'bun',
          args = { 'fmt', '--stdin-filepath', '$FILENAME' },
          cwd = function(_, ctx) return vim.fs.root(ctx.dirname, 'bun.lock') end,
          require_cwd = true,
        },
      },
      default_format_opts = { stop_after_first = true },
    },
  },
}
