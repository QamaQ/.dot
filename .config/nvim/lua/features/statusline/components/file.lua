local M = {}

-- Mirrors lualine.nvim's filename component (master):
--   path:            0 = name only, 1 = relative to cwd (tilde), 2 = absolute,
--                    3 = absolute with tilde, 4 = filename + immediate parent
--   shorting_target: max chars reserved; longer paths get each segment
--                    reduced to 1 char (2 if starts with "."), last one kept.
--                    0 disables shortening. Can be a function.
--   file_status:     show modified/readonly markers
--   newfile_status:  show [New] when the buffer is a new unsaved file
--   symbols:         { modified, readonly, unnamed, newfile }
local default_opts = {
  path = 0,
  shorting_target = 40,
  file_status = true,
  newfile_status = false,
  symbols = { modified = "[+]", readonly = "[-]", unnamed = "[No Name]", newfile = "[New]" },
}

local devicons = false

function M.icon(bufnr)
  if not devicons then
    local ok, module = pcall(require, "nvim-web-devicons")
    devicons = ok and module or false
  end
  if not devicons then
    return ""
  end
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
  local vars = vim.b[bufnr]
  if vars.file_icon == nil or vars.file_icon_name ~= name then
    local icon = devicons.get_icon(name, nil, { default = true })
    vars.file_icon = icon or ""
    vars.file_icon_name = name
  end
  return vars.file_icon
end

local function is_new_file()
  local filename = vim.fn.expand("%")
  return filename ~= ""
      and filename:match("^%a+://") == nil
      and vim.bo.buftype == ""
      and vim.fn.filereadable(filename) == 0
end

---shortens path by turning apple/orange -> a/orange (lualine algorithm)
local function shorten_path(path, sep, max_len)
  local len = #path
  if len <= max_len then
    return path
  end
  local segments = vim.split(path, sep)
  for idx = 1, #segments - 1 do
    if len <= max_len then
      break
    end
    local segment = segments[idx]
    local shortened = segment:sub(1, vim.startswith(segment, ".") and 2 or 1)
    segments[idx] = shortened
    len = len - (#segment - #shortened)
  end
  return table.concat(segments, sep)
end

local function filename_and_parent(path, sep)
  local segments = vim.split(path, sep)
  if #segments == 0 then
    return path
  elseif #segments == 1 then
    return segments[#segments]
  else
    return table.concat({ segments[#segments - 1], segments[#segments] }, sep)
  end
end

function M.render(opts)
  local o = vim.tbl_deep_extend("force", default_opts, opts or {})
  local sep = package.config:sub(1, 1)

  local data
  if o.path == 1 then
    data = vim.fn.expand("%:~:.")
  elseif o.path == 2 then
    data = vim.fn.expand("%:p")
  elseif o.path == 3 then
    data = vim.fn.expand("%:p:~")
  elseif o.path == 4 then
    data = filename_and_parent(vim.fn.expand("%:p:~"), sep)
  else
    data = vim.fn.expand("%:t")
  end

  if data == "" then
    data = o.symbols.unnamed
  end

  local shorting_target = o.shorting_target
  if type(shorting_target) == "function" then
    shorting_target = shorting_target()
  end
  if shorting_target ~= 0 then
    local windwidth = vim.o.laststatus == 3 and vim.go.columns or vim.fn.winwidth(0)
    local available = windwidth - shorting_target
    data = shorten_path(data, sep, available)
  end

  data = data:gsub("%%", "%%%%")

  local symbols = {}
  if o.file_status then
    if vim.bo.modified then
      table.insert(symbols, o.symbols.modified)
    end
    if vim.bo.modifiable == false or vim.bo.readonly == true then
      table.insert(symbols, o.symbols.readonly)
    end
  end
  if o.newfile_status and is_new_file() then
    table.insert(symbols, o.symbols.newfile)
  end

  local icon = M.icon()
  local head = icon ~= "" and (" " .. icon .. " ") or " "
  local status = #symbols > 0 and (" " .. table.concat(symbols, "")) or ""
  return "%#StFile#" .. head .. data .. status .. "%#StText#"
end

return M
