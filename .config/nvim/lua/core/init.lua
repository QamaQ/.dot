-- Núcleo de la configuración: opciones, autocmds y keymaps, más el arranque
-- diferido de las features que no deben estar en el camino crítico de inicio.

require("core.options")
require("core.autocmds")
require("core.keymaps")

-- La statusline se monta tras el primer frame (UIEnter) para sacar ~8 ms del
-- camino crítico de arranque (incluye el require de vim.diagnostic, ~3 ms).
--
-- Solo UIEnter a propósito. Se comprobó que añadir VimEnter como fallback no
-- sirve: VimEnter dispara ANTES que UIEnter, así que el guard "cargar una
-- sola vez" montaría la statusline en el camino crítico de todas formas
-- (+5 ms), mientras que UIEnter ya cubre cualquier UI adjunta (incluido
-- `--embed` / editores que hablan de RPC).
local stl_group = vim.api.nvim_create_augroup("my.statusline.load", { clear = true })
vim.api.nvim_create_autocmd("UIEnter", {
  group = stl_group,
  callback = function()
    require("features.statusline").setup()
  end,
})

-- LSP se registra de forma perezosa: fuera del camino crítico de arranque.
-- Carga con el evento `VeryLazy` de lazy.nvim, o antes si se abre un archivo
-- de un lenguaje soportado.
local lsp_group = vim.api.nvim_create_augroup("my.lsp.load", { clear = true })
local function load_lsp()
  require("features.lsp")
end
vim.api.nvim_create_autocmd("User", {
  group = lsp_group,
  pattern = "VeryLazy",
  once = true,
  callback = load_lsp,
})
vim.api.nvim_create_autocmd("FileType", {
  group = lsp_group,
  -- Debe cubrir los `filetypes` de los servidores en features/lsp/servers.lua,
  -- si no ese servidor solo adjunta en VeryLazy (más tarde).
  pattern = {
    "lua", "c", "cpp", "objc", "objcpp", "python", "qml", "json", "jsonc",
    "yaml", "yaml.ansible", "yaml.dockercompose", "toml", "rust",
  },
  once = true,
  callback = load_lsp,
})
