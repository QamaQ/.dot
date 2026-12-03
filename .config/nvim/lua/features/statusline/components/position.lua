local M = {}

local default_opts = {
  padding = true,
}

-- Lualine-style options:
--   padding:  pad line/column (e.g. " 12:3 ") vs compact
function M.render(opts)
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	local loc = o.padding and "%3l:%-2c" or "%l:%c"
	return "%#StPos# " .. loc .. " %p%%%#StText# "
end

return M
