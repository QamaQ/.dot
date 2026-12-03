-- Shared spinner driver for the statusline.
--   - frames are advanced every 80ms based on wall time (lualine-style)
--   - a single 80ms timer redraws the statusline while ANY component animates,
--     so multiple spinners (LSP, lazy) share one redraw loop.
local redraw = require("features.statusline.redraw")

local M = {}

local timer = nil
local busy = 0

local function start()
	if timer then
		return
	end
	timer = vim.uv.new_timer()
	timer:start(80, 80, redraw.schedule)
end

local function stop()
	if timer then
		timer:stop()
		timer:close()
		timer = nil
	end
end

-- A component started animating.
function M.acquire()
	busy = busy + 1
	start()
end

-- A component stopped animating.
function M.release()
	busy = math.max(0, busy - 1)
	if busy == 0 then
		stop()
	end
end

-- Current frame for a 1-indexed frame list, advanced every 80ms.
function M.frame(frames)
	if not frames or #frames == 0 then
		return ""
	end
	local hrtime = (vim.uv or vim.loop).hrtime
	return frames[math.floor(hrtime() / (1e6 * 80)) % #frames + 1]
end

return M
