local api = vim.api
local script = debug.getinfo(1, 'S').source:sub(2)
local dir = vim.fs.dirname(vim.fs.dirname(vim.fs.normalize(script))) .. '/examples/'
local function goto_line(n) api.nvim_win_set_cursor(0, { n, 2 }) end
local function edit(path) vim.cmd.edit(vim.fn.fnameescape(dir .. path)) end
local function ensure(fn, message)
  assert(vim.wait(18000, fn, 60), message)
end
local function has_output(buf, text)
  for _, mark in ipairs(api.nvim_buf_get_extmarks(buf, -1, 0, -1, { details = true })) do
    local props = mark[4]
    for _, line in ipairs(props.virt_lines or {}) do
      local chunks = {}
      for _, chunk in ipairs(line) do chunks[#chunks+1] = chunk[1] end
      if table.concat(chunks):find(text, 1, true) then return true end
    end
  end
  return false
end
local ready = {}
api.nvim_create_autocmd('User', {
  pattern = 'MoltenKernelReady',
  callback = function(ev) ready[ev.data.kernel_id] = true end,
})
local function ensure_ready()
  local id = vim.fn.MoltenRunningKernels(true)[1]
  ensure(function() return ready[id] end, 'kernel not ready: ' .. tostring(id))
end
local function press_run()
  assert(vim.fn.maparg(vim.g.maplocalleader .. 'rc', 'n') ~= '')
  local keys = vim.g.maplocalleader .. 'rc'
  api.nvim_feedkeys(keys, 'mtx', false)
end
local function run()
  local buf = api.nvim_get_current_buf()
  assert(api.nvim_buf_get_name(buf):match('demo%.cpp%.md$'))
  ensure(function() return vim.b.cpp_notebook_configured end, 'automatic initialization failed')
  local first = vim.fn.MoltenRunningKernels(true)
  assert(vim.bo.filetype == 'markdown' and #first == 1 and first[1] == 'xcpp20', vim.inspect(first))
  assert(not has_output(buf, 'CPP_MD_OK=42'), 'opening did not wait for explicit execution')
  local keeper = require('otter.keeper')
  keeper.sync_raft(buf)
  assert(#keeper.rafts[buf].code_chunks.cpp == 2, 'expected two cpp blocks')
  if vim.b.cpp_notebook_starting then
    goto_line(6)
    press_run()
    local namespace = api.nvim_get_namespaces()['molten-extmarks']
    assert(#api.nvim_buf_get_extmarks(buf, namespace, 0, -1, {}) == 0,
      'execution should not be dispatched during the kernel handshake')
  end
  ensure_ready()
  assert(not vim.b.cpp_notebook_starting, 'startup guard did not clear')
  goto_line(6)
  press_run()
  ensure(function() return has_output(buf, 'Done') end, 'first Markdown cell did not complete')
  goto_line(11)
  press_run()
  ensure(function() return has_output(buf, 'CPP_MD_OK=42') end, 'no real Molten virtual output in Markdown')
  print('PASS Markdown keymaps, execution state and live output CPP_MD_OK=42')

  edit('plain-control.md')
  assert(vim.bo.filetype == 'markdown' and not vim.b.cpp_notebook_configured)
  assert(vim.tbl_isempty(vim.fn.MoltenRunningKernels(true)))
  assert(vim.fn.maparg(vim.g.maplocalleader .. 'rc', 'n') == '')
  edit('second-unsaved.cpp.md')
  ensure(function() return vim.b.cpp_notebook_configured end, 'second buffer not configured')
  local second = vim.fn.MoltenRunningKernels(true)
  assert(#second == 1 and second[1] ~= first[1] and second[1]:match('^xcpp20'), vim.inspect(second))
  print('PASS ordinary .md excluded; second .cpp.md gets its own kernel')

  edit('demo.qmd')
  local qmd = api.nvim_get_current_buf()
  assert(vim.bo.filetype == 'quarto')
  assert(vim.fn.exists(':QuartoPreview') == 2 and vim.fn.executable('quarto') == 1)
  assert(vim.tbl_isempty(vim.fn.MoltenRunningKernels(true)), 'unexpected .qmd auto kernel')
  vim.cmd.MoltenInit('xcpp20')
  keeper.sync_raft(qmd)
  assert(#keeper.rafts[qmd].code_chunks.cpp == 2, 'expected two quarto cpp blocks')
  ensure_ready()
  goto_line(8)
  press_run()
  ensure(function() return has_output(qmd, 'Done') end, 'first Quarto cell did not complete')
  goto_line(13)
  press_run()
  ensure(function() return has_output(qmd, 'QUARTO_CPP_OK=42') end, 'no real Molten virtual output in .qmd')
  print('PASS Quarto runner .qmd virtual output QUARTO_CPP_OK=42')
end
local ok, err = xpcall(run, debug.traceback)
if not ok then
  io.stderr:write(err .. '\n')
  vim.cmd('cquit 1')
else
  vim.cmd('qa!')
end
