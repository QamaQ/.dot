-- API pública de la statusline.
--
-- La maquinaria vive en render.lua (secciones + dibujo), highlights.lua
-- (grupos de color) y modes.lua (nombres/colores de modo). Este módulo solo
-- expone la interfaz que usan layout.lua y los componentes custom.

local highlights = require("features.statusline.highlights")
local modes = require("features.statusline.modes")
local mode = require("features.statusline.components.mode")
local render = require("features.statusline.render")

local M = {}

-- Set bg/fg (or any attribute) for a whole component. Theme colors remain the
-- base; only the given attributes change. Palette keys ("blue", "fg_dim", ...)
-- are resolved on every highlight definition, so they follow theme changes;
-- hex values stay literal.
function M.color(name, spec)
  local groups = render.component_groups[name] or {}
  if name == "mode" then
    -- Badge groups are generated (and may include custom colors), so derive
    -- them instead of keeping a second hardcoded list.
    groups = {}
    for _, color in ipairs(highlights.mode_color_names()) do
      groups[#groups + 1] = "StMode" .. color
    end
  end
  for _, group in ipairs(groups) do
    highlights.override(group, spec)
  end
  highlights.define()
end

-- Override the bg/fg (or any attribute) of a single statusline highlight group.
function M.hl(group, spec)
  highlights.override(group, spec)
  highlights.define()
end

-- Current theme color palette, e.g. for custom components:
--   local c = stl.palette()
--   stl.hl("MyGroup", { fg = c.green, bg = c.fg_gutter })
function M.palette()
  return highlights.palette()
end

-- Personalize the mode component.
--   names:     mode char -> label, or a string applied to ALL modes
--              (defaults in features.statusline.modes)
--   colors:    mode char -> badge color name, or a string applied to ALL modes
--              (Blue/Green/Red/Magenta/Yellow/Teal/Green1 + custom)
--   add_color: color name -> hex             (defines a new badge color)
--   fg/bg:     a single hex (applies to ALL badges) or a table
--              color name -> hex (dynamic per badge color / mode)
--   sep:       separator drawn after the badge
function M.mode(opts)
  if type(opts.names) == "string" then
    for k in pairs(modes.names) do
      modes.names[k] = opts.names
    end
  elseif opts.names then
    for k, v in pairs(opts.names) do
      modes.names[k] = v
    end
  end
  if type(opts.colors) == "string" then
    for k in pairs(modes.colors) do
      modes.colors[k] = opts.colors
    end
  elseif opts.colors then
    for k, v in pairs(opts.colors) do
      modes.colors[k] = v
    end
  end
  if opts.add_color then
    for name, hex in pairs(opts.add_color) do
      highlights.add_mode_color(name, hex)
    end
    highlights.define()
  end
  local changed = false
  local function apply_attr(attr, value)
    if value == "mode" then
      return
    end
    if type(value) == "string" then
      for _, name in ipairs(highlights.mode_color_names()) do
        highlights.override("StMode" .. name, { [attr] = value })
      end
    elseif type(value) == "table" then
      for name, hex in pairs(value) do
        highlights.override("StMode" .. name, { [attr] = hex })
      end
    else
      return
    end
    changed = true
  end
  apply_attr("fg", opts.fg)
  apply_attr("bg", opts.bg)
  if changed then
    highlights.define()
  end
  if opts.sep ~= nil then
    mode.set({ sep = opts.sep })
  end
end

-- Register a component by name. fn() must return a statusline fragment (string).
-- If `section` is given ("left"/"center"/"right"), the component is also added
-- to it. `groups` (string or list) maps the component for M.color().
function M.component(name, fn, section, groups)
  render.components[name] = fn
  if groups then
    render.component_groups[name] = type(groups) == "string" and { groups } or groups
  end
  if section then
    M.add(section, name)
  end
end

-- Build a custom component.
-- opts:
--   name:    required, used with M.color()/M.remove()
--   section: "left"/"center"/"right" to add it
--   text:    string or function -> string
--   icon:    optional string or function -> string
--   fg:      static color, or "mode" / a function -> color name or hex
--            (dynamic fg like the mode badges; changes with the current mode)
--            "mode" uses the badge color of the current mode automatically
--   bg:      background; a color, "mode" (badge color of the current mode,
--            dynamic like fg="mode"), or "NONE" for transparent (default)
--   hl:      highlight group for the plain style (default: auto StCustom<Name>)
--   badge:   mode-badge style; a color name or function -> color name
--   sep:     separator drawn after a badge
--   render:  full control; overrides all of the above
--   groups:  highlight group(s) mapped for M.color()
function M.custom(opts)
  local name = assert(opts.name, "stl.custom: 'name' is required")

  local group = opts.hl
  local function resolve_color(v)
    if v == "" or v == nil then
      return nil
    end
    if type(v) ~= "string" or v:sub(1, 1) == "#" then
      return v
    end
    local hex = highlights.mode_color_hex(v) or highlights.palette()[v]
    if hex then
      return hex
    end
    local hl = vim.api.nvim_get_hl(0, { name = v })
    if hl.fg then
      return hl.fg
    end
    return v
  end
  -- Palette keys stay symbolic so highlights.define() re-resolves them on
  -- :colorscheme; other color names/groups are resolved now.
  local function static_color(v)
    if type(v) ~= "string" or v == "" or v == "mode" then
      return nil
    end
    if v:sub(1, 1) == "#" or highlights.palette()[v] then
      return v
    end
    return resolve_color(v)
  end
  local static = {
    fg = static_color(opts.fg),
    bg = static_color(opts.bg),
  }
  if next(static) then
    group = opts.hl or ("StCustom" .. name:gsub("[^%w_]", "_"))
    highlights.override(group, static)
    highlights.define()
  end

  local function value(v)
    local r = type(v) == "function" and v() or v
    return r == nil and "" or tostring(r)
  end

  local function body()
    local ic = value(opts.icon)
    local t = value(opts.text)
    return (ic ~= "" and ic .. " " or "") .. t
  end

  local draw
  if opts.render then
    draw = opts.render
  elseif opts.badge then
    draw = function()
      local color = value(opts.badge)
      local sep = opts.sep ~= nil and opts.sep or ""
      return ("%%#StMode%s# %s %%#StMode%sSep#"):format(color, body(), color) .. sep
    end
  elseif type(opts.fg) == "function" or opts.fg == "mode" or opts.bg == "mode" then
    local g = group or ("StCustom" .. name:gsub("[^%w_]", "_"))
    local mode_color = function()
      local m = vim.api.nvim_get_mode().mode
      return modes.colors[m] or "fg"
    end
    local get_fg
    if opts.fg == "mode" then
      get_fg = mode_color
    elseif type(opts.fg) == "function" then
      get_fg = function()
        return value(opts.fg)
      end
    elseif type(opts.fg) == "string" then
      get_fg = function()
        return opts.fg
      end
    else
      get_fg = function()
        return "NONE"
      end
    end
    local get_bg
    if opts.bg == "mode" then
      get_bg = mode_color
    elseif type(opts.bg) == "string" then
      get_bg = function()
        return opts.bg
      end
    else
      get_bg = function()
        return "NONE"
      end
    end
    local last = nil
    draw = function()
      local fg = resolve_color(get_fg()) or "NONE"
      local bg = resolve_color(get_bg()) or "NONE"
      local key = fg .. "|" .. bg
      if key ~= last then
        last = key
        vim.api.nvim_set_hl(0, g, { fg = fg, bg = bg })
      end
      return ("%%#%s# %s %%#StText#"):format(g, body())
    end
  else
    local hl = group or "StInfo"
    draw = function()
      return ("%%#%s# %s %%#StText#"):format(hl, body())
    end
  end

  local groups = opts.groups
  if not groups then
    if type(opts.fg) == "string" or type(opts.bg) == "string" then
      groups = group
    elseif type(opts.badge) == "string" then
      groups = "StMode" .. opts.badge
    end
  end
  M.component(name, draw, opts.section, groups)
end

-- Append components to a section. `section` accepts the lualine names
-- (lualine_a..lualine_z) and the legacy left/center/right. Items may be names
-- (string), functions, or lualine tables: { name, fmt = fn, color = { fg, bg } }.
function M.add(section, ...)
  local key = render.section_key(section)
  for _, item in ipairs({ ... }) do
    table.insert(render.sections[key], item)
  end
end

-- Replace a whole section with a new list of names/functions.
function M.set(section, list)
  render.sections[render.section_key(section)] = vim.deepcopy(list)
end

-- Remove components from a section by name.
function M.remove(section, ...)
  local key = render.section_key(section)
  local wanted = {}
  for _, item in ipairs({ ... }) do
    wanted[item] = true
  end
  local out = {}
  for _, item in ipairs(render.sections[key]) do
    local name = type(item) == "table" and item[1] or item
    if not wanted[name] then
      table.insert(out, item)
    end
  end
  render.sections[key] = out
end

function M.statusline()
  return render.render()
end

return M
