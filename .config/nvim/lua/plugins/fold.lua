return {
  "kevinhwang91/nvim-ufo",
  event = { "BufReadPost", "BufNewFile" },
  dependencies = {
    "kevinhwang91/promise-async",
    "nvim-treesitter/nvim-treesitter",
  },
  enabled = false,
  init = function()
    local icons = require("core.icons")

    -- Opciones recomendadas por ufo (el provider necesita foldlevel alto;
    -- ufo fija foldmethod/foldexpr por buffer, no hace falta tocarlos).
    vim.o.foldcolumn = "1"
    vim.o.foldlevel = 99
    vim.o.foldlevelstart = 99
    vim.o.foldenable = true
    vim.opt.fillchars:append({
      eob = " ",
      fold = " ",
      foldopen = icons.arrow.arrowOpen,
      foldinner = " ",
      foldclose =
          icons.arrow.arrowClosed,
      foldsep = " "
    })
    -- vim.o.fillchars = 'eob: ,fold: ,foldopen:,foldsep: ,foldinner: ,foldclose:'
  end,
  opts = {},
  config = function(_, opts)
    -- lazy no deduce el módulo `ufo` del nombre `nvim-ufo`; setup explícito.
    require("ufo").setup(opts)
  end,
  keys = {
    { "zR", function() require("ufo").openAllFolds() end,               desc = "Open all folds" },
    { "zM", function() require("ufo").closeAllFolds() end,              desc = "Close all folds" },
    { "zK", function() require("ufo").peekFoldedLinesUnderCursor() end, desc = "Preview folded lines" },
  },
}
