return {
  {
    'neovim/nvim-lspconfig',
    lazy = false,
  },
  {
    'nvim-telescope/telescope.nvim',
    version = '*',
    dependencies = {
      'nvim-lua/plenary.nvim',
    },
    opts = {},
    keys = {
      { '<leader>ff', '<cmd>Telescope find_files<CR>', desc = 'Find files' },
      { '<leader>fg', '<cmd>Telescope live_grep<CR>', desc = 'Live grep' },
      { '<leader>fb', '<cmd>Telescope buffers<CR>', desc = 'Find buffers' },
      { '<leader>fh', '<cmd>Telescope help_tags<CR>', desc = 'Find help tags' },
      {
        'gd',
        function()
          require('telescope.builtin').lsp_definitions()
        end,
        desc = 'Go to definition',
      },
      {
        'gr',
        function()
          require('telescope.builtin').lsp_references()
        end,
        desc = 'Go to references',
      },
      {
        'gi',
        function()
          require('telescope.builtin').lsp_implementations()
        end,
        desc = 'Go to implementation',
      },
    },
  },
}
