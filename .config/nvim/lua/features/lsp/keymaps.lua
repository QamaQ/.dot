-- Keymaps del LSP.
--
-- Solo cuando un cliente se adjunta a un buffer (LspAttach): no ensucian
-- buffers sin LSP y quedan buffer-local.

local sev = vim.diagnostic.severity

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('my.lsp.on_attach', { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, silent = true, desc = desc })
    end

    -- Navegación (instantánea, sin picker): definición, declaración,
    -- implementación, tipo.
    map('n', 'gd', vim.lsp.buf.definition, 'LSP: definition')
    map('n', 'gD', vim.lsp.buf.declaration, 'LSP: declaration')
    map('n', 'gi', vim.lsp.buf.implementation, 'LSP: implementation')
    map('n', 'gt', vim.lsp.buf.type_definition, 'LSP: type definition')

    -- Referencias con Telescope: un picker brilla acá (suele haber varias).
    map('n', 'gr', function()
      require('telescope.builtin').lsp_references()
    end, 'LSP: references')

    -- UI del cliente.
    map('n', 'K', vim.lsp.buf.hover, 'LSP: hover')
    map('i', '<C-k>', vim.lsp.buf.signature_help, 'LSP: signature help')

    -- Acciones.
    map('n', '<leader>rn', vim.lsp.buf.rename, 'LSP: rename')
    map('n', '<leader>ca', vim.lsp.buf.code_action, 'LSP: code action')

    -- Navegación de diagnósticos: ]d/[d para todos, ]e/[e solo errores.
    map('n', ']d', function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, 'Next diagnostic')
    map('n', '[d', function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, 'Prev diagnostic')
    map('n', ']e', function()
      vim.diagnostic.jump({ count = 1, severity = sev.ERROR, float = true })
    end, 'Next error')
    map('n', '[e', function()
      vim.diagnostic.jump({ count = -1, severity = sev.ERROR, float = true })
    end, 'Prev error')

    -- Inlay hints: se activan solo para clientes que los soportan. Se dejan
    -- APAGADOS por defecto (lua_ls los satura de anotaciones); el toggle es
    -- buffer-local. Para auto-activarlos, cambiar enable(false) por true.
    if vim.lsp.inlay_hint then
      vim.lsp.inlay_hint.enable(false, { bufnr = buf })
      map('n', '<leader>ih', function()
        local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = buf })
        vim.lsp.inlay_hint.enable(not enabled, { bufnr = buf })
      end, 'LSP: toggle inlay hints')
    end
  end,
})
