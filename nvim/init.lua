-- Standalone entry point. Use with -u and a distinct NVIM_APPNAME.
local path = debug.getinfo(1, 'S').source:sub(2)
local root = vim.fs.dirname(vim.fs.normalize(path))
vim.opt.rtp:prepend(root)
vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

local lockfile = root .. '/lazy-lock.json'
local pin = vim.json.decode(table.concat(vim.fn.readfile(lockfile), '\n'))['lazy.nvim'].commit
local lazy = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazy .. '/lua/lazy/init.lua') then
  local function git(args)
    local result = vim.system(vim.list_extend({ 'git' }, args), { text = true }):wait()
    assert(result.code == 0, result.stderr)
  end
  git({ 'clone', '--filter=blob:none', 'https://github.com/folke/lazy.nvim.git', lazy })
  git({ '-C', lazy, 'checkout', '--detach', pin })
end
vim.opt.rtp:prepend(lazy)
vim.opt.rtp:prepend(vim.fn.stdpath('data') .. '/site')
require('lazy').setup({
  lockfile = lockfile,
  performance = { rtp = { paths = { root, vim.fn.stdpath('data') .. '/site' } } },
  spec = {
    { 'nvim-treesitter/nvim-treesitter', branch = 'main', lazy = false },
    { import = 'plugins' },
  },
})
