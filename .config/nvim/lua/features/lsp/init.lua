-- LSP: configuración de diagnósticos, capabilities y arranque de los
-- servidores.
--
-- Este módulo se carga de forma perezosa (ver core/init.lua): está fuera del
-- camino crítico de arranque.
--
--   features/lsp/servers.lua -> configuración por servidor
--   features/lsp/keymaps.lua -> keymaps buffer-local al adjuntar un cliente

local sev = vim.diagnostic.severity
local icons = require("core.icons")

vim.diagnostic.config({
  virtual_text = {
    prefix = "",
  },
  underline = true,
  -- false a propósito: con true los diagnósticos se recalculan en cada
  -- keystroke (parpadeo + coste con servidores pesados como pyright).
  update_in_insert = false,
  severity_sort = true,
  -- Borde redondeado en los floats (hover, signature, diagnósticos) sin
  -- tocar el resto de la UI (winborder solo afecta a floats de Neovim).
  float = { border = "rounded" },
  signs = {
    text = {
      [sev.ERROR] = icons.diagnostics.error .. " ",
      [sev.WARN]  = icons.diagnostics.warning .. " ",
      [sev.INFO]  = icons.diagnostics.info .. " ",
      [sev.HINT]  = icons.diagnostics.hint .. " ",
    },
  },
})

-- blink.cmp NO auto-registra sus capabilities: sin esto el LSP funciona pero
-- los snippets y algunos items llegan incompletos. Se aplica a TODOS los
-- servidores vía el config global '*'; cada servidor mergea lo suyo encima.
vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(),
})

require("features.lsp.servers")
require("features.lsp.keymaps")
