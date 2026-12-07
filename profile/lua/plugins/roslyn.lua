return {
  {
    'seblyng/roslyn.nvim',
    ft = 'cs',
    opts = {
      -- Unity keeps generated .sln/.csproj files at the project root while
      -- scripts commonly live in nested Assets directories.
      broad_search = true,
      filewatching = 'auto',
    },
    config = function(_, opts)
      require('roslyn').setup(opts)
    end,
  },
}
