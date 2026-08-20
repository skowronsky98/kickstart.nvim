return {
  {
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      local treesitter = require 'nvim-treesitter'
      local install = require 'nvim-treesitter.install'
      install.prefer_git = true
      install.compilers = { 'clang', 'gcc' }

      treesitter.install {
        'c',
        'go',
        'html',
        'javascript',
        'markdown',
        'markdown_inline',
        'php',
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
