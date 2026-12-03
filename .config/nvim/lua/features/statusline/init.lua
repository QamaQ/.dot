-- Statusline: fachada del módulo.
--
--   api.lua          -> API pública (color, hl, palette, mode, custom, add...)
--   setup.lua        -> arranque, opciones y carga de layout.lua
--   autocmds.lua     -> autocmds que refrescan la statusline
--   redraw.lua       -> redrawstatus coalescido
--   render.lua       -> estado de las secciones + dibujo
--   highlights.lua   -> grupos de highlight
--   modes.lua        -> nombres y colores por modo
--   layout.lua       -> personalización del usuario (qué se muestra)
--   components/      -> un archivo por componente
--
-- La maquinaria no depende de esta fachada: solo se importa aquí para
-- registrar los componentes built-in y exponer setup().

local api = require("features.statusline.api")
local setup = require("features.statusline.setup")
local builtin = require("features.statusline.components")

for name, fn in pairs(builtin) do
  api.component(name, fn)
end

api.setup = setup.setup

return api
