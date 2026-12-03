local sep = ""

local M = {}

function M.set(opts)
  if opts.sep ~= nil then
    sep = opts.sep
  end
end

function M.render(name, color)
  return ("%%#StMode%s#%s %%#StMode%sSep#%s"):format(color, name, color, sep)
end

return M
