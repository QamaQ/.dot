-- Treesitter
-- vim.cmd('syntax off') -- Make it obvious if treesitter is missing
--
-- El highlight lo aporta la API core de Neovim (vim.treesitter), no el
-- plugin: así sigue funcionando aunque nvim-treesitter no esté instalado.
-- El plugin (lua/plugins/treesitter.lua) solo se encarga de instalar los
-- parsers que falten.
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('my.treesitter', { clear = true }),
  callback = function()
    if vim.bo.buftype == "" then
      pcall(vim.treesitter.start)
    end
  end,
})
