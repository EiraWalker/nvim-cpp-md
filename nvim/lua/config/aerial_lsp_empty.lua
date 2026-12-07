local M = {}

local function finish_empty_outline(outline)
  if not vim.api.nvim_buf_is_loaded(outline) then return end
  local source = vim.b[outline].source_buffer
  if not source or not vim.api.nvim_buf_is_loaded(source) then return end
  local data = require('aerial.data')
  local loading = require('aerial.loading')
  if data.has_received_data(source) and not data.has_symbols(source) and loading.is_loading(outline) then
    loading.set_loading(outline, false)
    require('aerial.render').update_aerial_buffer(outline)
  end
end

function M.setup()
  local callbacks = require('aerial.backends.lsp.callbacks')
  if callbacks.symbol_callback == M.wrapper then return end
  local original = callbacks.symbol_callback
  M.wrapper = function(err, result, ctx, config)
    if err or (result and not vim.tbl_isempty(result)) then
      return original(err, result, ctx, config)
    end
    local buf = ctx.bufnr
    if not buf or not vim.api.nvim_buf_is_loaded(buf)
      or (ctx.version and ctx.version ~= vim.lsp.util.buf_versions[buf])
      or not require('aerial.backends').is_backend_attached(buf, 'lsp')
      or require('aerial.data').has_received_data(buf) then
      return
    end
    local client = vim.lsp.get_client_by_id(ctx.client_id)
    if client and vim.lsp.buf_is_attached(buf, client.id) then
      -- The upstream handler ignores an empty reply. Finish only the first
      -- load; keep an existing outline while the user is editing a draft.
      callbacks.handle_symbols({}, buf, client.name)
    end
  end
  callbacks.symbol_callback = M.wrapper
  -- The window can open after an empty result has already been cached.
  vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('UserAerialEmptyOutline', { clear = true }),
    pattern = 'aerial',
    callback = function(e) vim.schedule(function() finish_empty_outline(e.buf) end) end,
  })
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype == 'aerial' then
      vim.schedule(function() finish_empty_outline(buf) end)
    end
  end
end

return M
