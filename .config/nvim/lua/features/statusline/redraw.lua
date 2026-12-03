-- Redraw coalescido de la statusline.
--
-- Varios eventos pueden ocurrir en el mismo tick del event loop (git, LSP,
-- diagnósticos...). Programar un `redrawstatus` por evento provoca redraws
-- redundantes; este módulo agrupa todos en uno.

local M = {}

local pending = false

function M.schedule()
  if pending then
    return
  end
  pending = true
  vim.schedule(function()
    pending = false
    vim.cmd("redrawstatus")
  end)
end

return M
