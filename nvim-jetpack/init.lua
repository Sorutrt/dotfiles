vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

local jetpack_path = vim.fn.stdpath('data') .. '/site/pack/jetpack/opt/vim-jetpack'
local jetpack_available = vim.fn.isdirectory(jetpack_path) == 1
local jetpack_can_sync = vim.fn.isdirectory(jetpack_path .. '/.git') == 1

if not jetpack_available then
  vim.fn.mkdir(vim.fn.fnamemodify(jetpack_path, ':h'), 'p')
  vim.fn.system({ 'git', 'clone', '--depth', '1', 'https://github.com/tani/vim-jetpack', jetpack_path })
  jetpack_available = vim.v.shell_error == 0
  jetpack_can_sync = jetpack_available
end

if jetpack_available then
  vim.cmd('packadd vim-jetpack')

  local jetpack = require('jetpack')
  local nvim_tree_commands = {
    'NvimTreeOpen',
    'NvimTreeClose',
    'NvimTreeToggle',
    'NvimTreeFocus',
    'NvimTreeFindFile',
  }

  vim.api.nvim_create_autocmd('User', {
    pattern = 'JetpackPost:nvim-tree.lua',
    callback = function()
      require('nvim-tree').setup({
        renderer = {
          group_empty = true,
        },
        update_focused_file = {
          enable = true,
          update_root = false,
        },
        view = {
          width = 32,
        },
      })
    end,
  })

  vim.api.nvim_create_autocmd('User', {
    pattern = 'JetpackPost:bufferline.nvim',
    callback = function()
      require('bufferline').setup({
        options = {
          mode = 'buffers',
          always_show_bufferline = true,
          left_mouse_command = 'buffer %d',
        },
      })
    end,
  })

  jetpack.begin()
  jetpack.add('tani/vim-jetpack', { opt = true })
  jetpack.add('sainnhe/everforest')
  jetpack.add('nvim-tree/nvim-web-devicons', { opt = true })
  jetpack.add('akinsho/bufferline.nvim', {
    requires = { 'nvim-web-devicons' },
  })
  jetpack.add('nvim-tree/nvim-tree.lua', {
    cmd = nvim_tree_commands,
    requires = { 'nvim-web-devicons' },
  })
  jetpack.add('ibhagwan/fzf-lua')
  jetpack['end']()
else
  vim.notify('Failed to install vim-jetpack: ' .. jetpack_path, vim.log.levels.ERROR)
end

vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.opt.encoding = 'utf-8'
vim.opt.fileencoding = 'utf-8'
vim.opt.backup = false
vim.opt.title = true
vim.opt.relativenumber = true
vim.opt.wrap = false
vim.opt.cursorline = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.smartindent = true
vim.opt.expandtab = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.termguicolors = true
vim.opt.showtabline = 2

vim.g.everforest_background = 'hard'
vim.g.everforest_better_performance = 0
vim.g.everforest_cursor = 'red'
pcall(vim.cmd.colorscheme, 'everforest')

local opts = { noremap = true, silent = true }

vim.keymap.set({ 'n', 'v' }, '<Space>', '<Nop>', opts)

vim.keymap.set('n', '<C-h>', '<C-w>h', opts)
vim.keymap.set('n', '<C-j>', '<C-w>j', opts)
vim.keymap.set('n', '<C-k>', '<C-w>k', opts)
vim.keymap.set('n', '<C-l>', '<C-w>l', opts)
vim.keymap.set('n', 'x', '"_x', opts)
vim.keymap.set('n', '<leader>t', '<Cmd>NvimTreeToggle<CR>', opts)
vim.keymap.set('n', '<leader>f', function()
  require('fzf-lua').files({
    previewer = 'builtin',
    winopts = { preview = { hidden = false } },
  })
end, { desc = 'Search files' })
vim.keymap.set('n', '<leader>g', function()
  require('fzf-lua').live_grep({
    previewer = 'builtin',
    winopts = { preview = { hidden = false } },
  })
end, { desc = 'Search lines' })
vim.keymap.set('n', '<leader>s', '<Cmd>edit $MYVIMRC<CR>', opts)
vim.keymap.set('n', '<leader>r', '<Cmd>source $MYVIMRC<CR>', opts)
if jetpack_can_sync then
  vim.keymap.set('n', '<leader>j', '<Cmd>JetpackSync<CR>', opts)
end
vim.keymap.set('n', '<leader>w', '<Cmd>write<CR>', opts)
vim.keymap.set('n', '<leader>q', '<Cmd>quit<CR>', opts)
vim.keymap.set('i', 'jk', '<Esc>', opts)
