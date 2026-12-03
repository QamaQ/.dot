-- nvim-treesitter está en la rama main (rewrite): setup() solo acepta
-- install_dir; ya no gestiona highlight/indent/folds ni ensure_installed
-- (se ignorarían en silencio). El highlighting lo aporta el autocmd
-- FileType -> vim.treesitter.start() de core/autocmds/treesitter.lua.
--
-- El plugin no soporta lazy-loading (su README lo indica: los mappings
-- filetype -> lang de plugin/ tienen que existir antes del primer FileType),
-- así que se carga con lazy = false. El auto-install de parsers (tampoco
-- incluido en la rama main) se monta en config: si al abrir un archivo falta
-- el parser de su filetype, se instala en segundo plano y, al terminar, se
-- reenciende el highlight de los buffers afectados.
return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		-- langs con una instalación en curso (evita lanzar la misma dos veces)
		local installing = {}

		local function ensure_parser(lang)
			if installing[lang] then
				return
			end
			-- add() devuelve true si el parser ya se puede cargar desde la rtp
			-- (barato: tras la primera vez solo consulta _ts_has_language).
			if vim.treesitter.language.add(lang) then
				return
			end
			-- Solo instalar lenguajes soportados (tier 4 = unsupported no se
			-- instala); norm_languages() lo saltaría igual, pero así no avisa.
			local info = require("nvim-treesitter.parsers")[lang]
			if not info or info.tier == 4 then
				return
			end

			installing[lang] = true
			require("nvim-treesitter").install({ lang }):await(function()
				-- la tabla es plano Lua: seguro aunque el callback llegue en
				-- contexto rápido; lo que toca API va a la cola principal.
				installing[lang] = nil
				vim.schedule(function()
					-- El FileType ya se disparó y el highlight falló en silencio
					-- (parser ausente): reintentar solo en los buffers de ese lang.
					for _, buf in ipairs(vim.api.nvim_list_bufs()) do
						if vim.api.nvim_buf_is_loaded(buf)
								and vim.bo[buf].buftype == ""
								and vim.bo[buf].filetype ~= ""
								and vim.treesitter.language.get_lang(vim.bo[buf].filetype) == lang then
							pcall(vim.treesitter.start, buf, lang)
						end
					end
				end)
			end)
		end

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("my.treesitter.auto_install", { clear = true }),
			callback = function(ev)
				if vim.bo[ev.buf].buftype ~= "" then
					return -- ayuda, terminales, buffers speciales
				end
				ensure_parser(vim.treesitter.language.get_lang(ev.match) or ev.match)
			end,
		})

		-- Seguro extra: si el plugin carga con un buffer ya abierto (FileType
		-- anterior al config), cubrir también ese buffer.
		if vim.bo.buftype == "" and vim.bo.filetype ~= "" then
			ensure_parser(vim.treesitter.language.get_lang(vim.bo.filetype) or vim.bo.filetype)
		end
	end,
}
