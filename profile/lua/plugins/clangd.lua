return {
  {
    'neovim/nvim-lspconfig',
    config = function()
      local clangd = vim.fn.exepath('clangd')
      if clangd == '' then
        for _, candidate in ipairs({
          'D:/LLVM/bin/clangd.exe',
          'C:/Program Files/LLVM/bin/clangd.exe',
        }) do
          if vim.fn.executable(candidate) == 1 then
            clangd = candidate
            break
          end
        end
      end
      if clangd == '' then
        vim.notify('C/C++ LSP: clangd executable not found', vim.log.levels.WARN)
        return
      end

      local cmd = {
        clangd,
        '--background-index',
        '--clang-tidy',
        '--completion-style=detailed',
        '--header-insertion=never',
      }
      -- Query only trusted installed drivers, never an arbitrary project program.
      local drivers = {}
      for _, driver in ipairs({
        'D:/mingw64/bin/g++.exe',
        'D:/mingw64/bin/gcc.exe',
        'D:/LLVM/bin/clang++.exe',
        'D:/LLVM/bin/clang.exe',
      }) do
        if vim.fn.executable(driver) == 1 then
          table.insert(drivers, driver)
        end
      end
      if #drivers > 0 then
        table.insert(cmd, '--query-driver=' .. table.concat(drivers, ','))
      end

      local markers = {
        '.clangd', 'compile_commands.json', 'compile_flags.txt',
        'CMakeLists.txt', 'SConstruct', 'meson.build', 'Makefile', '.git',
      }
      vim.lsp.config('clangd', {
        cmd = function(dispatchers, config)
          return vim.lsp.rpc.start(cmd, dispatchers, {
            cwd = config.cmd_cwd, env = config.cmd_env, detached = config.detached,
          })
        end,
        root_markers = markers,
        root_dir = function(bufnr, on_dir)
          on_dir(vim.fs.root(bufnr, markers) or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
        end,
        before_init = function(params, config)
          if not config.root_dir then
            return
          end
          for _, relative in ipairs({ 'compile_commands.json', 'build/compile_commands.json' }) do
            local database = vim.fs.joinpath(config.root_dir, relative)
            if vim.uv.fs_stat(database) then
              params.initializationOptions = vim.tbl_extend('force', params.initializationOptions or {}, {
                compilationDatabasePath = vim.fs.dirname(database),
              })
              break
            end
          end
        end,
      })

      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('UserClangdLsp', { clear = true }),
        callback = function(event)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if not client or client.name ~= 'clangd' then
            return
          end
          if client:supports_method('textDocument/completion') then
            vim.lsp.completion.enable(true, client.id, event.buf, { autotrigger = true })
            vim.bo[event.buf].completeopt = 'menu,menuone,noselect,popup'
          end
          vim.api.nvim_buf_call(event.buf, function()
            local function map_if_free(lhs, rhs, description)
              if vim.fn.maparg(lhs, 'n') == '' then
                vim.keymap.set('n', lhs, rhs, { buffer = event.buf, desc = description })
              end
            end
            map_if_free('<leader>rn', vim.lsp.buf.rename, 'LSP: Rename symbol')
            map_if_free('<leader>ca', vim.lsp.buf.code_action, 'LSP: Code action')
          end)
        end,
      })

      vim.lsp.enable('clangd')
    end,
  },
}
