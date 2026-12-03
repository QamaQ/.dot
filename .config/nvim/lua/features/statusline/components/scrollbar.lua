local M = {}

local default_opts = {
  symbols = { filled = "█", empty = "░" },
  width = 8,
}

-- Lualine-style options:
--   symbols:  glyphs for the filled / empty track
--   width:    bar length in cells
function M.render(opts)
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	local total = vim.fn.line("$")
	if total <= 1 then
		return ""
	end
	local cur = vim.fn.line(".")
	local pos = math.ceil((cur / total) * o.width)
	local filled = string.rep(o.symbols.filled, pos)
	local empty = string.rep(o.symbols.empty, o.width - pos)
	return "%#StScrollFilled#" .. filled .. "%#StScrollEmpty#" .. empty .. " %#StText#"
end

return M
