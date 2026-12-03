local icons = require("core.icons")

local M = {}

function M.clients()
	if vim.b.lsp_clients == nil then
		local clients = vim.lsp.get_clients({ bufnr = 0 })
		local names = {}
		for _, client in ipairs(clients) do
			table.insert(names, client.name)
		end
		vim.b.lsp_clients = table.concat(names, ", ")
	end
	return vim.b.lsp_clients
end

function M.invalidate(bufnr)
	local buf = bufnr or vim.api.nvim_get_current_buf()
	vim.b[buf].lsp_clients = nil
end

local default_opts = {
	show_connected_clients = true,
	icon = icons.connected,
}

-- Lualine-style options:
--   show_connected_clients:  list connected clients
--   icon:                    glyph before the client list
function M.render(opts)
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	local clients = o.show_connected_clients and M.clients() or ""
	if clients == "" then
		return ""
	end
	return "%#StLsp# " .. o.icon .. " " .. clients .. " %#StText#"
end

return M
