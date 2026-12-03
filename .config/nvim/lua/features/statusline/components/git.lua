local icons = require("core.icons")
local redraw = require("features.statusline.redraw")

local M = {}

local cache = {}     -- key -> { branch = string, added = number, modified = number, removed = number }
local pending = {}   -- key -> true
local generation = 0 -- bumped on invalidate; stale in-flight refreshes are discarded
local last_refresh = 0

local function cache_key(cwd, source)
  return cwd .. "\0" .. tostring(source or "")
end

local function stdout(out)
  if out.code ~= 0 then
    return ""
  end
  return vim.trim(out.stdout or "")
end

local function refresh(cwd, source)
  local key = cache_key(cwd, source)
  if pending[key] then
    return
  end
  pending[key] = true
  local gen = generation
  local result = { branch = "", added = 0, modified = 0, removed = 0 }

  -- Fast path: not a git repo (or subdir of one) -> nothing to query. This
  -- avoids spawning `git` processes for every non-repo cwd (home, /tmp...).
  if not vim.fs.find(".git", { upward = true, path = cwd, limit = 1 })[1] then
    pending[key] = nil
    cache[key] = result
    return
  end

  -- Branch and diff run in parallel; publish the cache only when both are
  -- done so the first render after a refresh always has complete data.
  local remaining = 2
  local function finish()
    remaining = remaining - 1
    if remaining > 0 then
      return
    end
    pending[key] = nil
    if gen ~= generation then
      return
    end
    cache[key] = result
    redraw.schedule()
  end

  -- Branch: `branch --show-current`; on a detached HEAD it returns empty, so
  -- fall back to the short commit hash (like lualine).
  local function on_branch(branch)
    result.branch = branch or ""
    finish()
  end
  vim.system({ "git", "branch", "--show-current" }, { cwd = cwd, text = true }, function(out)
    local branch = stdout(out)
    if branch ~= "" then
      on_branch(branch)
    else
      vim.system({ "git", "rev-parse", "--short", "HEAD" }, { cwd = cwd, text = true }, function(o)
        on_branch(stdout(o))
      end)
    end
  end)

  -- Diff. `source` follows the lualine-style option:
  --   nil        unstaged changes (git diff --numstat)
  --   "HEAD"     staged + unstaged vs HEAD
  --   "staged"   index only (git diff --cached --numstat)
  --   "untracked"untracked files (git ls-files --others --exclude-standard),
  --              counted as added (1 per file; no line counts available)
  --   <rev>      any git revision
  local args
  if source == "staged" then
    args = { "git", "diff", "--cached", "--numstat" }
  elseif source == "untracked" then
    args = { "git", "ls-files", "--others", "--exclude-standard" }
  elseif source then
    args = { "git", "diff", source, "--numstat" }
  else
    args = { "git", "diff", "--numstat" }
  end
  vim.system(args, { cwd = cwd, text = true }, function(out)
    if out.code == 0 then
      for line in (out.stdout or ""):gmatch("[^\n]+") do
        if source == "untracked" then
          result.added = result.added + 1
        else
          -- numstat: <added>\t<removed>\t<path>; binary files use "-" columns.
          result.modified = result.modified + 1
          local a, r = line:match("^(%d+)%s+(%d+)%s+")
          if a and r then
            result.added = result.added + tonumber(a)
            result.removed = result.removed + tonumber(r)
          end
        end
      end
    end
    finish()
  end)
end

function M.branch(source)
  local cwd = vim.fn.getcwd()
  local key = cache_key(cwd, source)
  if cache[key] == nil then
    refresh(cwd, source)
    return ""
  end
  return cache[key].branch
end

function M.diff(source)
  local cwd = vim.fn.getcwd()
  local key = cache_key(cwd, source)
  if cache[key] == nil then
    refresh(cwd, source)
    return { added = 0, modified = 0, removed = 0 }
  end
  return cache[key]
end

function M.invalidate(force)
  local now = vim.uv.now()
  if not force and now - last_refresh < 5000 then
    return
  end
  last_refresh = now
  generation = generation + 1
  cache = {}
end

local default_opts = {
  -- Lualine-style: branch glyph, and diff symbols for added/modified/removed.
  symbols = {
    branch = icons.git.branch,
    added = "+",
    modified = "~",
    removed = "-",
  },
  colored = true,
  diff_color = {
    added = "StDiffAdd",
    modified = "StDiffMod",
    removed = "StDiffDel",
  },
  -- Diff against HEAD (staged + unstaged); nil = unstaged only, "staged" =
  -- index only, "untracked" = untracked files, o una revisión git.
  source = "HEAD",
}

-- Lualine-style options:
--   symbols:     glyphs for branch / added / modified / removed
--   colored:     per-change color vs single color
--   diff_color:  highlight group per change type
--   source:      nil, "staged", "untracked", o una revisión git (default "HEAD")
function M.render(opts)
  local o = vim.tbl_deep_extend("force", default_opts, opts or {})
  local parts = {}

  local branch = M.branch(o.source)
  if branch ~= "" then
    table.insert(parts, ("%%#StGit# %s %s"):format(o.symbols.branch, branch))
  end

  local diff = M.diff(o.source)
  if diff.added > 0 or diff.modified > 0 or diff.removed > 0 then
    local pieces = {}
    for _, key in ipairs({ "added", "modified", "removed" }) do
      local n = diff[key]
      if n > 0 then
        local hl = o.colored and o.diff_color[key] or "StGit"
        table.insert(pieces, ("%%#%s#%s%s"):format(hl, o.symbols[key], n))
      end
    end
    table.insert(parts, table.concat(pieces, " "))
  end

  if #parts == 0 then
    return ""
  end
  return table.concat(parts, " %#StText#") .. " %#StText#"
end

return M
