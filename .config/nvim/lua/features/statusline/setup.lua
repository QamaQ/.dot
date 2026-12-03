-- Arranque y configuración de la statusline.
--
-- setup(opts) con argumentos solo aplica opciones/secciones (lo usa
-- layout.lua). setup() sin argumentos monta la statusline: define los
-- highlights, instala la expresión de 'statusline', registra los autocmds y
-- carga layout.lua.

local api = require("features.statusline.api")
local autocmds = require("features.statusline.autocmds")
local highlights = require("features.statusline.highlights")
local render = require("features.statusline.render")

local M = {}

local SECTIONS = {
  { "a", "lualine_a" },
  { "b", "lualine_b" },
  { "c", "lualine_c" },
  { "x", "lualine_x" },
  { "y", "lualine_y" },
  { "z", "lualine_z" },
}

local function configure(opts)
  for _, pair in ipairs(SECTIONS) do
    local items = opts.sections and opts.sections[pair[2]]
    if items then
      render.sections[pair[1]] = items
    end
  end

  local o = opts.options or {}
  if o.section_separators then
    render.options.section_separators =
      vim.tbl_extend("force", render.options.section_separators, o.section_separators)
  end
  if o.component_separators then
    render.options.component_separators =
      vim.tbl_extend("force", render.options.component_separators, o.component_separators)
  end

  for _, pair in ipairs(SECTIONS) do
    for _, item in ipairs(render.sections[pair[1]]) do
      if type(item) == "table" and item.color and type(item[1]) == "string" then
        api.color(item[1], item.color)
      end
    end
  end
end

function M.setup(opts)
  if opts then
    configure(opts)
    return
  end

  highlights.define()

  vim.o.laststatus = 3
  -- Cache the render function instead of `require`-ing the module on every
  -- statusline evaluation (each keystroke and each animation tick).
  _G.__statusline = api.statusline
  vim.o.statusline = "%!v:lua.__statusline()"

  autocmds.register()

  -- Personalización del usuario: qué componentes van en cada sección, con
  -- qué colores y qué componentes custom.
  local ok, cfg = pcall(require, "features.statusline.layout")
  if not ok then
    vim.notify("statusline config error: " .. cfg, vim.log.levels.ERROR)
  elseif type(cfg) == "function" then
    cfg(api)
  end
end

return M
