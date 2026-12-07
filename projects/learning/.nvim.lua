-- D:/code/learning/.nvim.lua
-- F5: 编译并运行 src/<name>.cpp（MSVC + AddressSanitizer）
local pwsh = "C:/Program Files/WindowsApps/Microsoft.PowerShell_7.7.0.0_x64__8wekyb3d8bbwe/pwsh.exe"

local group = vim.api.nvim_create_augroup("CppPracticeBuild", { clear = true })

local last_win = nil -- 上一次打开的终端窗口

-- 从缓冲区路径推导项目根目录：<root>/src/<name>.cpp
local function project_root(path)
    return path:match("^(.-)/src/[^/]+%.cpp$")
end

local function open_term()
    -- 先开新窗口，再关掉上一次的终端窗口（同时终止仍在运行的任务），
    -- 这样即使从终端窗口里按 F5 也不会越堆越多
    local old = last_win

    vim.cmd("botright 15new")

    local win = vim.api.nvim_get_current_win()
    if old and old ~= win and vim.api.nvim_win_is_valid(old) then
        vim.api.nvim_win_close(old, true)
    end

    vim.bo.bufhidden = "wipe"
    vim.bo.swapfile = false
    last_win = win
end

local function build()
    local bufname = vim.api.nvim_buf_get_name(0)
    if bufname == "" then
        return
    end

    local path = bufname:gsub("\\", "/")
    local root = project_root(path:lower())
    if not root then
        vim.notify("F5: 只对 <项目>/src/*.cpp 生效", vim.log.levels.WARN)
        return
    end

    -- 保存当前文件
    if vim.bo.modified then
        vim.cmd("write")
    end

    local name = vim.fn.fnamemodify(path, ":t:r")

    open_term()

    vim.fn.jobstart({
        pwsh,
        "-NoLogo",
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", root .. "/build.ps1",
        name,
    }, {
        term = true,
        cwd = root,
    })

    vim.cmd("startinsert")
end

vim.api.nvim_create_autocmd({ "BufEnter", "FileType" }, {
    group = group,
    callback = function(event)
        local path = vim.api.nvim_buf_get_name(event.buf):gsub("\\", "/")
        if not project_root(path:lower()) then
            return
        end

        vim.keymap.set("n", "<F5>", build, {
            buffer = event.buf,
            silent = true,
            desc = "编译并运行 C++ (MSVC ASan)",
        })
    end,
})

local root = vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))
local path = vim.fs.joinpath(root, ".nvim", "lsp", "clangd.lua")
local code = vim.secure.read(path)
if code then
    assert(loadstring(code, "@" .. path))()(root)
end
