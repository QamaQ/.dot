-- Auto-format ("lint") on save (adapted from neovim docs :help auto-format)
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('my.lsp', { clear = true }),
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end
    if not client:supports_method('textDocument/willSaveWaitUntil')
        and client:supports_method('textDocument/formatting') then
      -- Un solo autocmd por buffer: si el cliente se reinicia (p. ej.
      -- :LspRestart o pyright re-attach) se acumularían formateos
      -- duplicados por save.
      -- `nvim_clear_autocmds` falla si el augroup todavía no existe (primer
      -- attach), de ahí el pcall; en los re-attach sí limpia el del buffer.
      pcall(vim.api.nvim_clear_autocmds, {
        group = 'my.lsp.fmt',
        buffer = ev.buf,
      })
      vim.api.nvim_create_autocmd('BufWritePre', {
        group = vim.api.nvim_create_augroup('my.lsp.fmt', { clear = false }),
        buffer = ev.buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = ev.buf, id = client.id, timeout_ms = 1000 })
        end,
      })
    end
  end,
})
