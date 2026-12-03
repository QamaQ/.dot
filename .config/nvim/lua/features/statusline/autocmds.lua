-- Autocmds que mantienen la statusline al día: tema, LSP, git, diagnósticos,
-- opciones del buffer y carga de plugins. Todos los refrescos pasan por
-- redraw.schedule() para agruparse en un solo `redrawstatus`.

local git = require("features.statusline.components.git")
local lazy = require("features.statusline.components.lazy")
local lsp = require("features.statusline.components.lsp")
local lsp_progress = require("features.statusline.components.lsp_progress")
local highlights = require("features.statusline.highlights")
local redraw = require("features.statusline.redraw")

local M = {}

function M.register()
  local group = vim.api.nvim_create_augroup("statusline", { clear = true })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      highlights.define()
    end,
  })

  vim.api.nvim_create_autocmd("LspProgress", {
    group = group,
    callback = function(ev)
      local kind = ev.data and ev.data.params and ev.data.params.value and ev.data.params.value.kind
      if kind and lsp_progress.handle(ev.data.client_id, kind) then
        redraw.schedule()
      end
    end,
  })

  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = { "LazyLoad", "LazyDone" },
    callback = function(ev)
      if lazy.update(ev.match) then
        redraw.schedule()
      end
    end,
  })

  vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "DirChanged", "BufWritePost" }, {
    group = group,
    callback = function(ev)
      git.invalidate(ev.event == "BufWritePost")
      -- The spinner only follows LSP work for the buffer being viewed.
      if ev.event == "BufEnter" and lsp_progress.sync() then
        redraw.schedule()
      end
    end,
  })

  vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
    group = group,
    callback = function()
      redraw.schedule()
    end,
  })

  vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
    group = group,
    callback = function(ev)
      lsp.invalidate(ev.buf)
      if ev.event == "LspDetach" then
        -- Drop progress state for clients that are gone; otherwise a missing
        -- "end" notification can keep the spinner timer running forever.
        lsp_progress.prune()
      end
      redraw.schedule()
    end,
  })

  vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function()
      redraw.schedule()
    end,
  })

  vim.api.nvim_create_autocmd("OptionSet", {
    group = group,
    pattern = { "filetype", "fileencoding", "fileformat", "expandtab", "shiftwidth", "tabstop" },
    callback = function()
      redraw.schedule()
    end,
  })
end

return M
