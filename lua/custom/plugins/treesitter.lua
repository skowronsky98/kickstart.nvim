return {
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install {
        'c',
        'go',
        'html',
        'javascript',
        'markdown',
        'markdown_inline',
        'php',
        'swift',
        'tsx',
        'typescript',
      }

      vim.treesitter.language.register('html', 'mjml')

      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          pcall(vim.treesitter.start)
        end,
      })
    end,
  },
}
