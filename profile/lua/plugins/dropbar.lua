return {
  {
    'Bekaboo/dropbar.nvim',
    opts = {
      bar = {
        enable = false,
      },
      menu = {
        win_configs = {
          anchor = function(menu)
            return menu.prev_menu and 'NW' or 'SW'
          end,
          row = function(menu)
            if menu.prev_menu then
              return menu.prev_menu.clicked_at
                  and menu.prev_menu.clicked_at[1] - vim.fn.line('w0')
                or 0
            end

            return menu.prev_win
                and vim.api.nvim_win_is_valid(menu.prev_win)
                and vim.api.nvim_win_get_height(menu.prev_win)
              or 0
          end,
          win = function(menu)
            return menu.prev_menu and menu.prev_menu.win or menu.prev_win
          end,
        },
      },
      sources = {
        path = {
          preview = false,
          -- Unity buffers should be relative to the project directory, not the
          -- Neovim working directory (which may be an Assets subdirectory).
          relative_to = function(buf, win)
            local filename = vim.api.nvim_buf_get_name(buf)
            local directory = filename ~= '' and vim.fs.dirname(filename) or nil

            while directory and directory ~= vim.fs.dirname(directory) do
              local version_file = vim.fs.joinpath(
                directory,
                'ProjectSettings',
                'ProjectVersion.txt'
              )
              if vim.uv.fs_stat(version_file) then
                return directory
              end
              directory = vim.fs.dirname(directory)
            end

            local ok, cwd = pcall(vim.fn.getcwd, win)
            return ok and cwd or vim.fn.getcwd()
          end,
        },
      },
    },
    config = function(_, opts)
      require('dropbar').setup(opts)

      vim.o.laststatus = 3
      vim.o.statusline = '%{%v:lua.dropbar()%}'
      vim.o.winbar = ''

      vim.api.nvim_set_hl(0, 'StatusLine', { link = 'Normal' })
      vim.api.nvim_set_hl(0, 'StatusLineNC', { link = 'Normal' })

      for _, win in ipairs(vim.api.nvim_list_wins()) do
        vim.wo[win].winbar = ''
      end

      local group = vim.api.nvim_create_augroup('dropbar_statusline', { clear = true })
      vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
        group = group,
        callback = function()
          local buf = vim.api.nvim_get_current_buf()
          local win = vim.api.nvim_get_current_win()
          vim.wo[win].winbar = ''
          _G.dropbar.bars[buf][win]:update()
        end,
        desc = 'Render dropbar in the bottom statusline',
      })

      vim.schedule(function()
        local buf = vim.api.nvim_get_current_buf()
        local win = vim.api.nvim_get_current_win()
        _G.dropbar.bars[buf][win]:update()
      end)
    end,
  },
}
