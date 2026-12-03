-- todo-comments: resalta TODO/FIXME/NOTE/HACK/PERF en el código y permite
-- buscarlos por todo el proyecto. Se carga por `keys` y por sus comandos,
-- así el highlight de los tags solo aparece cuando se abre la búsqueda
-- (sin coste en el camino crítico).
return {
	"folke/todo-comments.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	keys = {
		{
			"<leader>ft",
			function()
				require("todo-comments").jump_todo()
			end,
			desc = "Next TODO comment",
		},
		{
			"<leader>fT",
			function()
				require("todo-comments").jump_todo(-1)
			end,
			desc = "Prev TODO comment",
		},
	},
	cmd = { "TodoTrouble", "TodoQuickFix", "TodoLocList" },
	opts = {
		-- Signs en el signcolumn (consistente con los DiagnosticSign* de lsp.lua).
		signs = true,
		-- Keywords por defecto: TODO, FIX, FIXME, HACK, PERF, NOTE.
		keywords = {
			FIX = { icon = " ", color = "error", alt = { "FIXME", "BUG", "FIXIT", "ISSUE" } },
			PERF = { icon = "⚡", color = "warning", alt = { "OPTIM", "PERFORMANCE", "OPTIMIZE" } },
			NOTE = { icon = " ", color = "hint", alt = { "INFO" } },
		},
		-- Solo resaltar el tag y el texto, sin la cola `:` que sigue.
		highlight = { pattern = [[.*<(KEYWORDS)\s*:]] },
	},
}
