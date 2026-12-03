local icons = require("core.icons")

local M = {}

local severity = {
	error = vim.diagnostic.severity.ERROR,
	warn = vim.diagnostic.severity.WARN,
	info = vim.diagnostic.severity.INFO,
	hint = vim.diagnostic.severity.HINT,
}

local default_opts = {
	sources = { "nvim_diagnostic" },
	sections = { "error", "warn", "info", "hint" },
	symbols = {
		error = icons.diagnostics.error .. " ",
		warn = icons.diagnostics.warning .. " ",
		info = icons.diagnostics.info .. " ",
		hint = icons.diagnostics.hint .. " ",
	},
	colored = true,
	always_visible = false,
	diagnostics_color = {},
}

-- Lualine-style options:
--   sources:            only "nvim_diagnostic" is available
--   sections:           which severities to show (error/warn/info/hint)
--   symbols:            icon per severity (error/warn/info/hint)
--   colored:            per-severity color (StDiagErr..) vs single color
--   always_visible:     show severities even with 0 diagnostics
--   diagnostics_color:  highlight group override per severity
function M.render(opts)
	if vim.bo.buftype ~= "" then
		return ""
	end
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	local counts = vim.diagnostic.count(0)
	local parts = {}
	for _, name in ipairs(o.sections) do
		local sev = severity[name]
		if sev then
			local n = counts[sev] or 0
			if n > 0 or o.always_visible then
				local group = o.diagnostics_color[name]
				if not group then
					local label = name:sub(1, 1):upper() .. name:sub(2)
					group = o.colored and ("StDiag" .. label) or "StDiag"
				end
				local symbol = o.symbols[name] or ""
				table.insert(parts, (" %%#%s# %s%s"):format(group, symbol, n))
			end
		end
	end
	if #parts == 0 then
		return ""
	end
	return table.concat(parts) .. " %#StText#"
end

return M
