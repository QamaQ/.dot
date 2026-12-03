local anim = require("features.statusline.components.anim")

local M = {}

-- Show the indicator for this long after the last load event, so it only
-- appears while plugins are actually loading (startup or on-demand).
local WINDOW_MS = 1200

local loading = false
local loading_until = 0

local function stats()
	local ok, lazy = pcall(require, "lazy")
	if not ok then
		return nil
	end
	return lazy.stats()
end

local function now_ms()
	return (vim.uv or vim.loop).hrtime() / 1e6
end

-- Called from the `User LazyLoad` (each plugin load) and `User LazyDone`
-- (startup finished) autocmds. Returns true when the statusline needs a refresh.
function M.update(event)
	if event == "LazyDone" then
		if loading then
			loading = false
			anim.release()
		end
		return true
	end
	if not loading then
		loading = true
		anim.acquire()
	end
	loading_until = now_ms() + WINDOW_MS
	return true
end

local default_opts = {
	symbols = {
		spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
	},
	separator = " ",
	show_count = true,
}

-- Lualine-style options:
--   symbols.spinner: animation frames (advanced every 80ms)
--   separator:       separator between the spinner and the count
--   show_count:      show "loaded/total" while plugins are loading
function M.render(opts)
	local o = vim.tbl_deep_extend("force", default_opts, opts or {})
	if not loading then
		return ""
	end
	if now_ms() >= loading_until then
		loading = false
		anim.release()
		return ""
	end
	local frame = anim.frame(o.symbols.spinner)
	if frame == "" then
		return ""
	end
	local body = frame
	if o.show_count then
		local s = stats()
		if s and s.count and s.count > 0 then
			body = body .. o.separator .. (s.loaded or 0) .. "/" .. s.count
		end
	end
	return "%#StLsp# " .. body .. " %#StText#"
end

return M
