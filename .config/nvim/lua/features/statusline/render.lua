-- Estado del layout y dibujo del statusline.
--
-- - components:       nombre -> función que devuelve el fragmento del componente
-- - component_groups: nombre -> grupos de highlight (los usa M.color)
-- - sections:         secciones a..z (estilo lualine)
-- - options:          separadores de secciones y de componentes
--
-- La API pública vive en features/statusline/api.lua (re-exportada por
-- init.lua); este módulo es la maquinaria que hay debajo.

local terminal = require("features.statusline.components.terminal")
local file = require("features.statusline.components.file")

local M = {}

M.components = {}

M.component_groups = {
  recording = { "StRec" },
  file = { "StFile", "StMod" },
  diagnostics = { "StDiagErr", "StDiagWarn", "StDiagInfo", "StDiagHint" },
  lsp = { "StLsp" },
  lsp_progress = { "StLsp" },
  lazy = { "StLsp" },
  git = { "StGit", "StDiffAdd", "StDiffMod", "StDiffDel" },
  filetype = { "StFT" },
  fileinfo = { "StInfo" },
  scrollbar = { "StScrollFilled", "StScrollEmpty" },
  position = { "StPos" },
}

-- Lualine-style layout: a b c %= x y z (left side + right side, one flexible gap).
M.sections = {
  a = { "mode" },
  b = { "recording", "file" },
  c = {},
  x = { "lazy", "lsp_progress", "diagnostics", "lsp", "git", "filetype", "fileinfo" },
  y = { "scrollbar" },
  z = { "position" },
}

-- Old "left"/"center"/"right" names plus lualine names map onto the a..z slots.
M.section_alias = {
  left = "a",
  center = "c",
  right = "z",
  lualine_a = "a",
  lualine_b = "b",
  lualine_c = "c",
  lualine_x = "x",
  lualine_y = "y",
  lualine_z = "z",
}

M.options = {
  section_separators = { left = "", right = "" },
  component_separators = { left = "", right = "" },
}

-- Resuelve el nombre de una sección ("left", "lualine_x", ...) a su clave.
function M.section_key(name)
  return M.section_alias[name] or name
end

local function render_item(item)
  if type(item) == "function" then
    return item()
  elseif type(item) == "string" then
    local fn = M.components[item]
    return fn and fn() or ""
  elseif type(item) == "table" then
    local name = item[1]
    local s
    if type(name) == "function" then
      s = name(item)
    else
      local fn = M.components[name]
      s = fn and fn(item) or ""
    end
    if item.fmt and s ~= "" and s ~= nil then
      s = item.fmt(s)
    end
    return s
  end
  return ""
end

local function render_section(list, sep)
  local parts = {}
  for _, item in ipairs(list or {}) do
    local s = render_item(item)
    if s ~= "" and s ~= nil then
      table.insert(parts, s)
    end
  end
  return table.concat(parts, sep)
end

local function join(sep, ...)
  local parts = {}
  for i = 1, select("#", ...) do
    local s = select(i, ...)
    if s ~= "" and s ~= nil then
      table.insert(parts, s)
    end
  end
  return table.concat(parts, sep)
end

-- Statusline de una ventana que no es la activa. Reads the window's buffer,
-- not the current one (which may be a different window).
local function inactive(win)
  local bufnr = vim.api.nvim_win_get_buf(win)
  local bt = vim.bo[bufnr].buftype
  if bt == "terminal" then
    return "%#StNC# " .. terminal.command(bufnr) .. "%#StText#%="
  elseif bt ~= "" then
    return "%#StNC# [" .. bt .. "]%#StText#%="
  end
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
  if name == "" then
    return "%#StNC# [No Name]%#StText#%="
  end
  local icon = file.icon(bufnr)
  local prefix = icon ~= "" and (icon .. " ") or ""
  return "%#StNC# " .. prefix .. name .. "%m%#StText#%="
end

-- Dibuja el statusline de la ventana actual.
function M.render()
  -- nvim sets g:statusline_winid to the window being drawn during a real
  -- statusline evaluation; outside one it is nil, so fall back to the current
  -- window (active by default).
  local win = vim.g.statusline_winid
  if not win or win == 0 then
    win = vim.fn.win_getid()
  end
  if win ~= vim.api.nvim_get_current_win() then
    return inactive(win)
  end

  if vim.bo.buftype == "terminal" then
    return terminal.render()
  end

  local s = M.options.section_separators
  local c = M.options.component_separators
  local left = join(s.left,
    render_section(M.sections.a, c.left),
    render_section(M.sections.b, c.left),
    render_section(M.sections.c, c.left))
  local right = join(s.right,
    render_section(M.sections.x, c.right),
    render_section(M.sections.y, c.right),
    render_section(M.sections.z, c.right))
  return left .. "%=" .. right
end

return M
