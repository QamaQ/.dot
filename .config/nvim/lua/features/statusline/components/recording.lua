local M = {}

local default_opts = {
  recording_symbol = "@",
  recording_color = "StRec",
}

-- Lualine-style options:
--   recording_symbol: glyph shown before the register
--   recording_color:  highlight group for the symbol + register
function M.render(opts)
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	local reg = vim.fn.reg_recording()
	if reg == "" then
		return ""
	end
	return ("%%#StText# %%#%s#%s%s %%#StText#"):format(o.recording_color, o.recording_symbol, reg)
end

return M
