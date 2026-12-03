local M = {}

local overrides = {}
local mode_colors = {}
local defined = {}
local resolved_mode_colors = {}

local base_mode_colors = { "Blue", "Green", "Red", "Magenta", "Yellow", "Teal", "Green1" }
local base_mode_map = {
  Blue = "blue",
  Green = "green",
  Red = "red",
  Magenta = "magenta",
  Yellow = "yellow",
  Teal = "teal",
  Green1 = "green1",
}

-- All mode badge color names (theme defaults + custom ones).
function M.mode_color_names()
  local names = vim.deepcopy(base_mode_colors)
  for name in pairs(mode_colors) do
    table.insert(names, name)
  end
  return names
end

-- Resolved hex of a mode badge color name (theme or custom).
function M.mode_color_hex(name)
  return resolved_mode_colors[name]
end

-- Apply a per-group override. Only the given attributes are changed;
-- everything else keeps the theme value.
function M.override(group, spec)
  overrides[group] = vim.tbl_deep_extend("force", overrides[group] or {}, spec)
end

-- Register an extra mode badge color (StMode<Name> + StMode<Name>Sep).
function M.add_mode_color(name, hex)
  mode_colors[name] = hex
end

-- Palette keys (e.g. "blue", "fg_dim") are resolved every time highlights are
-- defined so overrides follow the active theme. Hex values stay literal.
local active_palette

local function resolve(value)
  if type(value) ~= "string" or value == "NONE" or value:sub(1, 1) == "#" then
    return value
  end
  return active_palette[value] or value
end

local function set(group, spec)
  local o = overrides[group]
  if o then
    spec = vim.tbl_extend("force", spec, o)
  end
  if spec.fg then
    spec.fg = resolve(spec.fg)
  end
  if spec.bg then
    spec.bg = resolve(spec.bg)
  end
  vim.api.nvim_set_hl(0, group, spec)
  defined[group] = true
end

local function color(group, fallback)
  local hl = vim.api.nvim_get_hl(0, { name = group })
  if hl.fg then
    return hl.fg
  end
  if hl.foreground then
    return hl.foreground
  end
  return fallback
end

local function teide_palette()
  if not (vim.g.colors_name and vim.g.colors_name:match("^teide")) then
    return nil
  end
  local ok, colors = pcall(function()
    return require("teide.colors").setup({
      style = require("teide.config").options.style,
    })
  end)
  if not ok or not colors then
    return nil
  end
  return {
    fg = colors.fg,
    fg_dark = colors.bg_statusline,
    fg_dim = colors.comment,
    fg_gutter = colors.fg_gutter,
    blue = colors.blue,
    green = colors.green,
    red = colors.red,
    magenta = colors.magenta,
    yellow = colors.yellow,
    teal = colors.teal,
    green1 = colors.green1,
  }
end

local function theme_palette()
  return {
    fg = color("Normal", "#E7EAEE"),
    fg_dark = color("EndOfBuffer", "#171B20"),
    fg_dim = color("Comment", "#586172"),
    fg_gutter = color("LineNr", "#474E5C"),
    blue = color("Directory", "#5CCEFF"),
    green = color("String", "#38FFA5"),
    red = color("ErrorMsg", "#F97791"),
    magenta = color("Keyword", "#B2A3FF"),
    yellow = color("Type", "#FFCB77"),
    teal = color("DiagnosticHint", "#41FFDC"),
    green1 = color("Constant", "#8FEBD3"),
  }
end

-- Current theme palette (teide colors, or a fallback derived from highlight
-- groups). Keys: fg, fg_dark, fg_dim, fg_gutter, blue, green, red, magenta,
-- yellow, teal, green1.
function M.palette()
  return teide_palette() or theme_palette()
end

function M.define()
  local c = M.palette()
  active_palette = c
  defined = {}

  set("StatusLine", { bg = "NONE" })
  set("StatusLineNC", { bg = "NONE" })
  set("StText", { fg = c.fg })
  set("StNC", { fg = c.fg_gutter })
  set("StFile", { fg = c.fg_dim, bold = true })
  set("StMod", { fg = c.red })
  set("StGit", { fg = c.fg_dim })
  set("StDiffAdd", { fg = c.green })
  set("StDiffMod", { fg = c.yellow })
  set("StDiffDel", { fg = c.red })
  set("StLsp", { fg = c.teal })
  set("StDiag", { fg = c.fg_dim })
  set("StFT", { fg = c.magenta })
  set("StPos", { fg = c.fg_dim })
  set("StRec", { fg = c.yellow })
  set("StInfo", { fg = c.fg_dim })
  set("StScrollFilled", { fg = c.fg })
  set("StScrollEmpty", { fg = c.fg_gutter })
  set("StDiagErr", { fg = c.red })
  set("StDiagWarn", { fg = c.yellow })
  set("StDiagInfo", { fg = c.blue })
  set("StDiagHint", { fg = c.teal })

  for name, key in pairs(base_mode_map) do
    local hex = c[key]
    resolved_mode_colors[name] = hex
    set("StMode" .. name, { fg = c.fg_dark, bg = hex, bold = true })
    set("StMode" .. name .. "Sep", { fg = hex, bg = "NONE" })
  end

  for name, hex in pairs(mode_colors) do
    resolved_mode_colors[name] = hex
    set("StMode" .. name, { fg = c.fg_dark, bg = hex, bold = true })
    set("StMode" .. name .. "Sep", { fg = hex, bg = "NONE" })
  end

  for group, spec in pairs(overrides) do
    if not defined[group] then
      local final = vim.deepcopy(spec)
      if final.fg then
        final.fg = resolve(final.fg)
      end
      if final.bg then
        final.bg = resolve(final.bg)
      end
      vim.api.nvim_set_hl(0, group, final)
    end
  end
end

return M
