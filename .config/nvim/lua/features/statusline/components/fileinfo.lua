local M = {}

function M.render()
  if vim.bo.buftype ~= "" then
    return ""
  end
  local enc = vim.bo.fileencoding
  if enc == "" then
    enc = vim.o.encoding
  end
  local ff = vim.bo.fileformat
  local ff_label = ff == "unix" and "LF" or ff:upper()
  local sw = vim.bo.shiftwidth > 0 and vim.bo.shiftwidth or vim.bo.tabstop
  local indent = vim.bo.expandtab and (sw .. "sp") or (sw .. "t")
  return table.concat({ enc:upper(), ff_label, indent }, " ")
end

return M
