-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false
vim.opt.clipboard = 'unnamedplus'
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.hlsearch = true

-- [[ Basic Keymaps ]]
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '[d', function()
  vim.diagnostic.jump { count = -1 }
end, { desc = 'Go to previous [D]iagnostic message' })
vim.keymap.set('n', ']d', function()
  vim.diagnostic.jump { count = 1 }
end, { desc = 'Go to next [D]iagnostic message' })
vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Copy path keymaps
vim.keymap.set('n', '<leader>cg', function()
  vim.fn.setreg('+', vim.fn.expand '%:p')
  print('Copied: ' .. vim.fn.expand '%:p')
end, { desc = 'Copy [g]lobal file path' })
vim.keymap.set('n', '<leader>cr', function()
  vim.fn.setreg('+', vim.fn.expand '%')
  print('Copied: ' .. vim.fn.expand '%')
end, { desc = 'Copy [r]elative file path' })
vim.keymap.set('n', '<leader>cf', function()
  vim.fn.setreg('+', vim.fn.expand '%:t')
  print('Copied: ' .. vim.fn.expand '%:t')
end, { desc = 'Copy [f]ilename' })

-- Terminal
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Window navigation
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Quickfix
vim.keymap.set('n', '<leader>j', ':cnext<CR>', { desc = 'Jump to the next item from quick fix list' })
vim.keymap.set('n', '<leader>k', ':cprev<CR>', { desc = 'Jump to the previous item from quick fix list' })

-- File explorer / buffer
vim.keymap.set('n', '<leader>E', ':Ex<CR>', { desc = 'Open file [E]xplorer' })
vim.keymap.set('n', '<leader>bd', ':bd!<CR>', { desc = '[B]uffer [D]elete' })
vim.keymap.set('n', '<leader>br', ':!rm %<CR>:bd!<CR>', { desc = '[B]uffer [R]emove' })

-- [[ Basic Autocommands ]]
vim.api.nvim_create_autocmd('VimLeavePre', {
  callback = function()
    -- Kill LSP servers (direct children communicating via stdio: ts_ls, terraformls, etc.)
    vim.fn.system(string.format('pkill -TERM -P %d 2>/dev/null; true', vim.fn.getpid()))
    -- prettierd daemonizes itself (double-fork) so it's never a direct child
    -- One `nvim --embed` per editor, this one included (the TUI is a second `nvim` process).
    local nvim_count = tonumber(vim.fn.system "pgrep -f 'nvim --embed' 2>/dev/null | wc -l") or 0
    if nvim_count <= 1 then
      vim.fn.system 'pkill -9 -x prettierd 2>/dev/null; true'
    end
  end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.on_yank()
  end,
})

-- [[ Install lazy.nvim ]]
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
end
vim.opt.rtp:prepend(lazypath)

-- [[ Configure plugins ]]
require('lazy').setup({
  'tpope/vim-sleuth',
  { import = 'custom.plugins' },
}, {
  ui = {
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- vim: ts=2 sts=2 sw=2 et
