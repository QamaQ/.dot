-- Punto de entrada de Neovim.
--
-- El orden importa:
--   1. core       -> opciones (mapleader), autocmds y keymaps.
--   2. core.lazy  -> gestor de plugins. Va al final porque los plugins
--                     heredan las opciones ya aplicadas.
vim.loader.enable()
require("core")
require("core.lazy")
