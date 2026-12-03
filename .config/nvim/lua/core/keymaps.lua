-- Keymaps globales (no buffer-local).
--
-- Los keymaps de cada plugin viven en su propio spec (lua/plugins/*.lua) y
-- los del LSP, buffer-local, en features/lsp/keymaps.lua.

local M = {}

local map = vim.keymap.set

-- Registra una lista de keymaps: { lhs, rhs, desc = ..., mode = ... }.
-- `mode` acepta un modo ("n") o una lista de modos ({"n", "x"}); por
-- defecto, "n".
function M.register(mappings)
  for _, m in ipairs(mappings) do
    map(m.mode or "n", m[1], m[2], { desc = m.desc })
  end
end

M.register({
  {
    "<leader>F",
    function()
      -- Sin cliente que soporte formateo, vim.lsp.buf.format solo emite un
      -- aviso feo; mejor comprobarlo y avisar con un mensaje claro.
      local formatter
      for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
        if client:supports_method("textDocument/formatting")
            or client:supports_method("textDocument/rangeFormatting") then
          formatter = client
          break
        end
      end
      if not formatter then
        vim.notify("Ningún LSP de este buffer soporta formateo", vim.log.levels.WARN)
        return
      end
      vim.lsp.buf.format({ async = true })
    end,
    desc = "Format",
    mode = { "n", "x" }
  },
  { "<C-t>", "<Cmd>lua require('features.terminal').toggle()<CR>", desc = "Toggle terminal" },
  { "<C-t>", "<Cmd>lua require('features.terminal').toggle()<CR>", desc = "Toggle terminal", mode = "t" },
  {
    "<leader>n",
    function()
      -- La columna se considera visible si number o relativenumber están
      -- activos; al ocultarla se desactivan ambos.
      local show = not (vim.wo.number or vim.wo.relativenumber)
      vim.wo.number = show
      vim.wo.relativenumber = false
    end,
    desc = "Toggle line numbers",
  },
  { "<C-h>", "<C-w>h",     desc = "Window left" },
  { "<C-j>", "<C-w>j",     desc = "Window down" },
  { "<C-k>", "<C-w>k",     desc = "Window up" },
  { "<C-l>", "<C-w>l",     desc = "Window right" },
  { "<C-s>", "<cmd>w<CR>", desc = "Guardar archivo actual" },
})

return M
