return {
  {
    "rachartier/tiny-cmdline.nvim",
    event = "VeryLazy",
    init = function()
      vim.o.cmdheight = 0
      require("tiny-cmdline").setup({
        position = {
          y = "10%",
        },
      })
    end,
  }

}
