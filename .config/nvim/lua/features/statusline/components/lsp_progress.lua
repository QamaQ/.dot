local anim = require("features.statusline.components.anim")

local M = {}

local work = {}
local animating = false

local function clients(filter)
	local fn = vim.lsp.get_clients or vim.lsp.get_active_clients
	return fn(filter)
end

local function visible_busy()
	for _, client in ipairs(clients({ bufnr = 0 })) do
		if (work[client.id] or 0) > 0 then
			return true
		end
	end
	return false
end

-- Keep the spinner running only while the current buffer has LSP work, so
-- progress from background buffers does not trigger redraws here.
function M.sync()
	local busy = visible_busy()
	if busy == animating then
		return false
	end
	animating = busy
	if busy then
		anim.acquire()
	else
		anim.release()
	end
	return true
end

-- Forget clients that are no longer active. Without this, a missing "end"
-- notification (or a client crash) would keep the spinner timer alive forever.
function M.prune()
	local active = {}
	for _, client in ipairs(clients()) do
		active[client.id] = true
	end
	for id in pairs(work) do
		if not active[id] then
			work[id] = nil
		end
	end
	return M.sync()
end

-- Called from the LspProgress autocmd ("begin"/"end"). Returns true when the
-- spinner state changed and the statusline needs a refresh.
function M.handle(client_id, kind)
	local count = work[client_id] or 0
	if kind == "begin" then
		work[client_id] = count + 1
	elseif kind == "end" then
		work[client_id] = math.max(0, count - 1)
	end
	return M.sync()
end

local default_opts = {
	symbols = {
		spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
		done = "✓",
		separator = " ",
	},
	ignore_lsp = {},
	show_done = true,
}

-- Lualine-style options (lsp_status spinner):
--   symbols.spinner:   animation frames (advanced every 80ms)
--   symbols.done:      symbol shown when all progress has finished
--   symbols.separator: unused; client names live in the "lsp" component
--   ignore_lsp:        list of LSP names to ignore
--   show_done:         show the done symbol when idle after progress
function M.render(opts)
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	local symbols = o.symbols or {}

	local attached = clients({ bufnr = 0 })
	if #attached == 0 then
		return ""
	end

	local contains = vim.list_contains or vim.tbl_contains
	local busy = false
	local done = false
	for _, client in ipairs(attached) do
		if not contains(o.ignore_lsp, client.name) then
			local count = work[client.id]
			if count ~= nil then
				if count > 0 then
					busy = true
				else
					done = true
				end
			end
		end
	end

	local body
	if busy then
		body = anim.frame(symbols.spinner)
	elseif done and o.show_done then
		body = symbols.done
	else
		return ""
	end
	if body == "" then
		return ""
	end
	return "%#StLsp# " .. body .. " %#StText#"
end

return M
