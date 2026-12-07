local quarto_bin = vim.env.NVIM_CPP_MD_QUARTO_BIN or 'D:/bin/quarto/bin'
local python = vim.env.NVIM_CPP_MD_PYTHON or 'D:/conda_envs/xeus-cpp/python.exe'

return {
  'quarto-dev/quarto-nvim',
  ft = 'quarto',
  cmd = { 'QuartoActivate', 'QuartoPreview', 'QuartoPreviewNoWatch' },
  dependencies = { 'jmbuhr/otter.nvim', 'nvim-treesitter/nvim-treesitter' },
  opts = {
    codeRunner = {
      enabled = true,
      default_method = function(cell, ignore_cols)
        -- Guard against the startup handshake racing the first execution.
        if vim.b.cpp_notebook_starting then
          vim.notify('C++ kernel is starting; wait for Molten to report it ready.', vim.log.levels.INFO)
          return
        end
        require('quarto.runner.molten').run(cell, ignore_cols)
      end,
    },
  },
  init = function()
    if vim.fn.executable('quarto') == 0 and vim.fn.executable(quarto_bin .. '/quarto.exe') == 1 then
      vim.env.PATH = quarto_bin .. ';' .. vim.env.PATH
    end
    if not vim.env.QUARTO_PYTHON then
      vim.env.QUARTO_PYTHON = python
    end
  end,
}
