return function(project_root)
    local base_cmd = vim.lsp.config.clangd.cmd
    local root = vim.fs.normalize(project_root):lower()
    local clangd23 = vim.fn.stdpath("data")
        .. "/lsp-tools/clangd-23.1.0/bin/clangd.exe"

    vim.lsp.config("clangd", {
        cmd = function(dispatchers, config)
            local dir = vim.fs.normalize(config.root_dir or ""):lower()
            if (dir == root or dir == root .. "/src")
                and vim.fn.executable(clangd23) == 1 then
                return vim.lsp.rpc.start({
                    clangd23, "--background-index", "--clang-tidy",
                    "--completion-style=detailed", "--header-insertion=never",
                }, dispatchers)
            end
            return base_cmd(dispatchers, config)
        end,
    })
end
