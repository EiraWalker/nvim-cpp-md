-- Align C++ access labels with their class block; members use one shiftwidth.
vim.opt_local.cinoptions:append('g0')
vim.b.undo_indent = (vim.b.undo_indent or 'setlocal cindent<') .. ' | setlocal cinoptions<'
