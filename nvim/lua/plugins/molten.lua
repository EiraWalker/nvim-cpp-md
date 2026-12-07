local python = vim.env.NVIM_CPP_MD_PYTHON or 'D:/conda_envs/xeus-cpp/python.exe'

return {
  'benlubas/molten-nvim',
  version = '^1.9.0',
  lazy = false, -- Remote-plugin entry points must be on the runtimepath.
  build = ':UpdateRemotePlugins',
  init = function()
    vim.g.python3_host_prog = python
    vim.g.molten_image_provider = 'none'
    vim.g.molten_virt_text_output = true
    vim.g.molten_virt_lines_off_by_1 = true
  end,
}
