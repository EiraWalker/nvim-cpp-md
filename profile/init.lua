-- 启动项目级配置文件
vim.opt.exrc = true

local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local output = vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    '--branch=stable',
    'https://github.com/folke/lazy.nvim.git',
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error('Failed to bootstrap lazy.nvim:\n' .. output)
  end
end

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.opt.number = true
vim.opt.termguicolors = true

-- 默认以 4 个空格缩进；文件类型和项目仍可覆盖。
vim.opt.autoindent = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

vim.cmd.colorscheme('retrobox')
vim.cmd('filetype plugin indent on')
vim.cmd('syntax enable')
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  spec = {
    { import = 'plugins' },
  },
})

local function jump_same_heading_level(direction)
  local row = vim.fn.line('.')
  local line = vim.fn.getline(row)

  -- 如果当前不在标题上，先找到当前所属的最近标题
  if not line:match('^#+%s') then
    local heading_row = vim.fn.search('^#\\+\\s', 'bnW')
    if heading_row == 0 then
      return
    end
    line = vim.fn.getline(heading_row)
  end

  local hashes = line:match('^(#+)')
  if not hashes then
    return
  end

  -- 要求 # 数量完全相同
  -- 例如 ## 只匹配 ## Title，不匹配 ### Title
  local pattern = '^' .. hashes .. '\\s'

  if direction == 'next' then
    vim.fn.search(pattern, 'W')
  else
    vim.fn.search(pattern, 'bW')
  end
end

vim.keymap.set('n', ']h', function()
  jump_same_heading_level('next')
end, { desc = 'Next heading at same level' })

vim.keymap.set('n', '[h', function()
  jump_same_heading_level('prev')
end, { desc = 'Previous heading at same level' })
