local icons = require("core.icons")
local mode = require("features.statusline.components.mode")
local position = require("features.statusline.components.position")

local M = {}

function M.command(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr or 0)
	local cmd = name:match("term://.*//%d+:(.*)$")
	if cmd == nil or cmd == "" then
		cmd = name:match("term://.*//(.*)$")
	end
	if cmd and cmd ~= "" then
		return vim.fn.fnamemodify(cmd, ":t")
	end
	return vim.o.shell or ""
end

function M.render()
	return table.concat({
		mode.render("TERMINAL", "Green1"),
		"%#StFile# " .. icons.terminal .. " " .. M.command(),
		" %#StMod#%m%r%#StText#",
		"%=",
		position.render(),
	})
end

return M
