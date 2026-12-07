return {
  {
    'stevearc/aerial.nvim',
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
    },
    lazy = false,
    opts = {
      -- Keep the outline visible whenever the current buffer has symbols.
      open_automatic = true,
      lazy_load = false,
      -- Markdown headings are the outline; do not ask otter-ls for document symbols.
      backends = {
        markdown = { 'treesitter', 'markdown' },
        quarto = { 'treesitter', 'markdown' },
        _ = { 'treesitter', 'lsp', 'markdown', 'asciidoc', 'man' },
      },
      layout = {
        default_direction = 'left',
      },
    },
    config = function(_, opts)
      require('config.aerial_lsp_empty').setup()
      require('aerial').setup(opts)
      vim.keymap.set('n', '<leader>a', '<cmd>AerialToggle!<CR>')
    end,
  },
}
