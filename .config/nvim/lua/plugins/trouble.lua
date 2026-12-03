-- trouble.nvim: panel con la lista de diagnostics (errores/warnings) del LSP.
-- Duplica el quickfix y navega entre problemas sin llenar la cmdline.
-- Se carga por `keys` (lazy).
return {
	"folke/trouble.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	keys = {
		{ "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>",             desc = "Diagnostics (Trouble)" },
		{ "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer diagnostics (Trouble)" },
		{ "<leader>xs", "<cmd>Trouble symbols toggle<CR>",                 desc = "Symbols (Trouble)" },
		{ "<leader>xl", "<cmd>Trouble lsp toggle<CR>",                     desc = "LSP refs/defs (Trouble)" },
	},
	opts = {
		-- Los signs del panel se toman de `vim.diagnostic.config` `signs.text`
		-- (definido en lsp.lua), así la apariencia es consistente con el gutter.
		-- `indent` añade la guía vertical de anidamiento en el panel.
		icons = { indent = true },
		focus = true,
	},
}
