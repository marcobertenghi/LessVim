-- LSP: basedpyright (types, completion, navigation) + ruff (lint, format)
-- Server binaries must be on PATH: basedpyright-langserver and ruff (see README).
-- Server settings live in lsp/basedpyright.lua and lsp/ruff.lua.

-- Show diagnostics inline (off by default since Neovim 0.11)
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
})

-- Native manual completion options; automatic completion is handled by Blink.
vim.opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    -- basedpyright owns hover docs (K); ruff only lints and formats
    if client.name == 'ruff' then
      client.server_capabilities.hoverProvider = false
    end
  end,
})

-- Keep the override local to this buffer, including across LSP restarts.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'python',
  callback = function(args)
    vim.api.nvim_buf_create_user_command(args.buf, 'RuffSaveToggle', function()
      vim.b.ruff_save_disabled = not vim.b.ruff_save_disabled
      local state = vim.b.ruff_save_disabled and 'disabled' or 'enabled'
      vim.notify('Ruff import sorting and formatting on save ' .. state .. ' for this buffer')
    end, { desc = 'Toggle Ruff import sorting and formatting on save' })
  end,
})

-- BufWritePre must wait for both edits. A null result means no changes,
-- whereas request_sync can report failures either locally or via the server.
local function ruff_request(client, bufnr, method, params)
  local reply, err = client:request_sync(method, params, 1000, bufnr)
  if not reply or reply.err then
    local reason = reply and reply.err.message or err or 'request failed'
    vim.notify(('Ruff %s: %s'):format(method, reason), vim.log.levels.WARN)
    return
  end
  return reply.result
end

local function organize_imports(client, bufnr)
  -- Request only organizeImports. fixAll can remove imports still being written.
  local actions = ruff_request(client, bufnr, 'textDocument/codeAction', {
    textDocument = vim.lsp.util.make_text_document_params(bufnr),
    range = { start = { line = 0, character = 0 }, ['end'] = { line = 0, character = 0 } },
    context = { only = { 'source.organizeImports.ruff' }, diagnostics = {} },
  })
  for _, action in ipairs(actions or {}) do
    if not action.edit and action.data then
      action = ruff_request(client, bufnr, 'codeAction/resolve', action)
    end
    if action and action.edit then
      vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
    end
  end
end

vim.api.nvim_create_autocmd('BufWritePre', {
  pattern = { '*.py', '*.pyi' },
  callback = function(args)
    if vim.b[args.buf].ruff_save_disabled then return end
    local client = vim.lsp.get_clients({ bufnr = args.buf, name = 'ruff' })[1]
    if not client then return end

    -- Format the updated document after import sorting, even with I001 disabled.
    if client:supports_method('textDocument/codeAction', args.buf) then
      organize_imports(client, args.buf)
    end
    if client:supports_method('textDocument/formatting', args.buf) then
      local params = vim.lsp.util.make_formatting_params()
      local edits = ruff_request(client, args.buf, 'textDocument/formatting', params)
      if edits then
        vim.lsp.util.apply_text_edits(edits, args.buf, client.offset_encoding)
      end
    end
  end,
})

vim.lsp.enable({ 'basedpyright', 'ruff' })
