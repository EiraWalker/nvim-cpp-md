local api = vim.api
local kernel = 'xcpp20'
local group = api.nvim_create_augroup('LocalCppMarkdownNotebook', { clear = true })
local starting = {}

api.nvim_create_autocmd('User', {
  group = group,
  pattern = 'MoltenKernelReady',
  callback = function(ev)
    local buf = starting[ev.data.kernel_id]
    starting[ev.data.kernel_id] = nil
    if buf and api.nvim_buf_is_valid(buf) then vim.b[buf].cpp_notebook_starting = nil end
  end,
})

local function is_cpp_markdown(buf)
  return vim.bo[buf].buftype == '' and vim.bo[buf].filetype == 'markdown'
    and api.nvim_buf_get_name(buf):lower():sub(-7) == '.cpp.md'
end

local function configure_cpp_markdown(ev)
  local buf = ev.buf
  if not is_cpp_markdown(buf) then return end

  -- Run after filetype hooks and the startup remote-plugin manifest have loaded.
  vim.schedule(function()
    if not api.nvim_buf_is_loaded(buf) or not is_cpp_markdown(buf)
      or vim.b[buf].cpp_notebook_configured then return end
    api.nvim_buf_call(buf, function()
      local ok, err = pcall(function()
        local attached = vim.fn.MoltenRunningKernels(true)
        if #attached == 0 then
          vim.cmd.MoltenInit(kernel)
          attached = vim.fn.MoltenRunningKernels(true)
          assert(attached[1], 'kernel did not attach')
          starting[attached[1]] = buf
          vim.b[buf].cpp_notebook_starting = true
        end
        require('quarto') -- lazy.nvim loads Quarto and otter, even in Markdown.
        -- Use standard Markdown fences (```cpp) without changing Quarto's .qmd settings.
        require('otter').activate({ 'cpp' }, true, true)
        vim.keymap.set('n', '<localleader>rc', function()
          local lang = require('otter.keeper').get_current_language_context()
          if lang ~= 'cpp' then
            vim.notify('Place the cursor inside a cpp code block.', vim.log.levels.INFO)
            return
          end
          vim.cmd.QuartoSend()
        end, { buffer = buf, desc = 'Run C++ code block' })
        vim.b[buf].cpp_notebook_configured = true
      end)
      if not ok then
        vim.notify('C++ Markdown notebook: ' .. tostring(err), vim.log.levels.ERROR)
      end
    end)
  end)
end

api.nvim_create_autocmd({ 'BufEnter', 'BufFilePost' }, {
  group = group,
  callback = configure_cpp_markdown,
})

api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'quarto',
  callback = function(ev)
    vim.keymap.set('n', '<localleader>rc', '<cmd>QuartoSend<CR>',
      { buffer = ev.buf, desc = 'Run Quarto code block' })
    vim.keymap.set('n', '<localleader>ra', '<cmd>QuartoSendAll<CR>',
      { buffer = ev.buf, desc = 'Run all Quarto blocks in the current language' })
  end,
})
