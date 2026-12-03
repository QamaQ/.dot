local M = {
	"saghen/blink.cmp",
	version = "1.*",
	-- CmdlineEnter es imprescindible: `cmdline.enabled` de abajo no puede
	-- funcionar si blink solo se carga al entrar en Insert, y `:` / `/` son
	-- los primeros comandos que se teclean en una sesión nueva.
	event = { "InsertEnter", "CmdlineEnter" },
	dependencies = { "rafamadriz/friendly-snippets" },
}

M.config = function()
	local blink = require("blink.cmp")

	blink.setup({
		keymap = {
			preset = "default",
			["<Tab>"] = { "snippet_forward", "fallback" },
			["<S-Tab>"] = { "snippet_backward", "fallback" },
			["<CR>"] = { "accept", "fallback" },
			["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
		},

		appearance = {
			kind_icons = require("core.icons.kinds"),
		},

		completion = {
			accept = {
				-- Añade el cierre `)`/`]` al aceptar una función/método
				-- (blink lo gestiona por tokens semánticos; complementa a
				-- nvim-autopairs, que solo cubre los pares al escribir).
				auto_brackets = { enabled = true },
			},
			documentation = {
				auto_show = false,
				auto_show_delay_ms = 500,
			},
			ghost_text = { enabled = false },
			list = {
				selection = {
					preselect = false,
					auto_insert = false,
				},
			},
			menu = {
				draw = {
					align_to = "cursor",
					columns = {
						{ "kind_icon" },
						{ "label",    gap = 0 },
					},
					components = {
						kind_icon = {
							ellipsis = false,
							text = function(ctx)
								return ctx.kind_icon
							end,
							highlight = function(ctx)
								return { { group = ctx.kind_hl, priority = 10000 } }
							end,
						},
					},
				},
			},
		},

		signature = { enabled = true },

		sources = {
			default = { "lsp", "path", "snippets", "buffer" },
			providers = {
				lsp = {
					score_offset = 100,
					fallbacks = { "buffer" },
				},
				buffer = {
					score_offset = -5,
					max_items = 5,
				},
			},
		},

		-- Completion on the command line (`:` and `/`).
		cmdline = {
			enabled = true,
			keymap = { preset = "cmdline" },
			sources = { "cmdline", "buffer" },
			completion = {
				menu = { auto_show = true },
				list = {
					selection = { preselect = true, auto_insert = true },
				},
			},
		},
	})

	-- Fondo transparente: blink enlaza estos grupos a Pmenu/NormalFloat, que
	-- en el tema tienen bg sólido. Copiamos el fg y anulamos el bg. La
	-- selección (BlinkCmpMenuSelection -> PmenuSel) y el thumb del scrollbar
	-- se mantienen visibles.
	local function define_transparent_highlights()
		local pmenu = vim.api.nvim_get_hl(0, { name = "Pmenu", link = false })
		local normal_float = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
		local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })

		local function set(group, source)
			vim.api.nvim_set_hl(0, group, {
				fg = source.fg or normal.fg,
				ctermfg = source.ctermfg or normal.ctermfg,
				bg = "NONE",
			})
		end

		set("BlinkCmpMenu", pmenu)
		set("BlinkCmpMenuBorder", pmenu)
		set("BlinkCmpDoc", normal_float)
		set("BlinkCmpDocBorder", normal_float)
		set("BlinkCmpDocSeparator", normal_float)
		set("BlinkCmpSignatureHelp", normal_float)
		set("BlinkCmpSignatureHelpBorder", normal_float)

		-- El gutter del scrollbar pinta toda la columna con PmenuSbar (bg
		-- sólido). Lo dejamos transparente; el thumb sigue visible. El fg es
		-- irrelevante (son espacios), pero hace falta para que el grupo no
		-- quede vacío y blink no lo vuelva a enlazar con `default = true`.
		vim.api.nvim_set_hl(0, "BlinkCmpScrollBarGutter", {
			fg = normal.fg,
			ctermfg = normal.ctermfg,
			bg = "NONE",
		})
	end

	define_transparent_highlights()

	-- blink reaplica sus grupos (con `default = true`) en ColorScheme, así que
	-- volvemos a anular el bg después de cada cambio de tema.
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("my.blink.transparent", { clear = true }),
		callback = define_transparent_highlights,
	})
end

return M
