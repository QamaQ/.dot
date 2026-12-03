-- Autocmds del núcleo. Cada módulo cubre una concern concreta y registra su
-- propio augroup; este archivo solo los carga.
--
-- Los autocmds que pertenecen a un plugin concreto (por ejemplo el
-- auto-install de parsers de treesitter) viven en el spec del plugin, en
-- lua/plugins/.

require("core.autocmds.lsp") -- formateo al guardar vía LSP
require("core.autocmds.yank") -- highlight del yank
require("core.autocmds.treesitter") -- arranque del highlight de treesitter
require("core.autocmds.fmt") -- formateo con black (python)
