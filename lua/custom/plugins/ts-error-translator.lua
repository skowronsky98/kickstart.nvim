return {
  {
    'dmmulroy/ts-error-translator.nvim',
    -- ft = { 'typescript', 'typescriptreact', 'javascript', 'javascriptreact' },
    opts = {
      servers = {
        'ts_ls',
        'tsc',
      },
      auto_attach = true,
    },
  },
}
