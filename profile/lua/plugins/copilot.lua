return {
  'github/copilot.vim',
  -- Load before FileType/VimEnter so Copilot starts its own client automatically.
  lazy = false,
  init = function()
    -- On Windows npx is a command shim, not an executable for Neovim's LSP spawn.
    if vim.fn.has('win32') == 1 then
      vim.g.copilot_version = false -- Use the server bundled with the locked plugin.
      local fallback = vim.fs.joinpath(vim.env.APPDATA, 'fnm/node-versions/v22.17.1/installation/node.exe')
      if vim.fn.executable('node') == 0 and vim.fn.executable(fallback) == 1 then
        vim.g.copilot_node_command = fallback
      end
    end
  end,
}
