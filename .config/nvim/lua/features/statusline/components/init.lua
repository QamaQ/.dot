-- Componentes built-in: nombre -> función(opts) -> fragmento de statusline.
--
-- Se registran desde features/statusline/init.lua con api.component(); así
-- los módulos de components/ no dependen de la fachada ni de la API.

local modes = require("features.statusline.modes")
local mode = require("features.statusline.components.mode")
local file = require("features.statusline.components.file")
local recording = require("features.statusline.components.recording")
local diagnostics = require("features.statusline.components.diagnostics")
local lsp = require("features.statusline.components.lsp")
local lsp_progress = require("features.statusline.components.lsp_progress")
local lazy = require("features.statusline.components.lazy")
local git = require("features.statusline.components.git")
local fileinfo = require("features.statusline.components.fileinfo")
local scrollbar = require("features.statusline.components.scrollbar")
local position = require("features.statusline.components.position")

local M = {}

function M.mode()
  local m = vim.api.nvim_get_mode().mode
  return mode.render(modes.names[m] or m:upper(), modes.colors[m] or "Blue")
end

M.recording = recording.render
M.file = file.render
M.diagnostics = diagnostics.render
M.lsp = lsp.render
M.lsp_progress = lsp_progress.render
M.lazy = lazy.render
M.git = git.render
M.position = position.render

function M.filetype()
  local ft = vim.bo.filetype
  if ft == "" then
    return ""
  end
  return ("%%#StFT# %s %%#StText#"):format(ft)
end

function M.fileinfo()
  if vim.bo.buftype ~= "" then
    return ""
  end
  return "%#StInfo# " .. fileinfo.render() .. " %#StText#"
end

function M.scrollbar()
  if vim.bo.buftype ~= "" then
    return ""
  end
  return scrollbar.render()
end

return M
