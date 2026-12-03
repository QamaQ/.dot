return {
	"MeanderingProgrammer/render-markdown.nvim",
	ft = { "markdown", "quarto" },
	dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
	-- Si no encuentras mini.nvim ya instalado, render-markdown usa
	-- nvim-web-devicons (que ya trae neo-tree) para los iconos.
	---@module 'render-markdown'
	---@type render.md.UserConfig
	opts = {},
}
