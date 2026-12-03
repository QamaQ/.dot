-- Telescope: buscador fuzzy. Se carga por `keys` (lazy), nunca en el camino
-- crítico. Se usa `telescope-fzf-native` para el sorter (C, mucho más rápido
-- que el sorter Lua por defecto) — si no se compila, telescope cae solo al
-- sorter de Lua sin romper nada.
return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    {
      "nvim-telescope/telescope-fzf-native.nvim",
      build = "make",
      -- Solo compila si hay un C compiler; si no, telescope usa el sorter
      -- Lua por defecto (sin error, solo un poco más lento).
      cond = function()
        return vim.fn.executable("cc") == 1 or vim.fn.executable("gcc") == 1
      end,
    },
  },
  keys = {
    { "<leader>ff", "<cmd>Telescope find_files<CR>",           desc = "Find files" },
    { "<leader>fg", "<cmd>Telescope live_grep<CR>",            desc = "Live grep" },
    { "<leader>fb", "<cmd>Telescope buffers<CR>",              desc = "Buffers" },
    { "<leader>fr", "<cmd>Telescope oldfiles<CR>",             desc = "Recent files" },
    { "<leader>fh", "<cmd>Telescope help_tags<CR>",            desc = "Help tags" },
    { "<leader>fs", "<cmd>Telescope lsp_document_symbols<CR>", desc = "Document symbols" },
    { "<leader>fd", "<cmd>Telescope diagnostics<CR>",          desc = "Diagnostics" },
  },
  config = function()
    local actions = require("telescope.actions")

    require("telescope").setup({
      defaults = {
        -- Sin border y sin prompt inicial: más vertical space para la lista.
        prompt_prefix = "",
        selection_caret = " ",
        path_display = { "smart" },
        -- Neo-tree ya ocupa la izquierda; Telescope abre a pantalla completa.
        layout_config = {
          prompt_position = "top",
        },
        sorting_strategy = "ascending",
        mappings = {
          i = {
            -- <Esc> cierra el picker (en vez de pasar a normal mode).
            ["<Esc>"] = actions.close,
            ["<C-j>"] = actions.move_selection_next,
            ["<C-k>"] = actions.move_selection_previous,
          },
        },
      },
      pickers = {
        find_files = {
          -- Mostrar archivos ocultos, pero manteniendo el respeto a
          -- .gitignore de fd/rg (mismo criterio que neo-tree: dotfiles sí,
          -- ignorados por git no).
          hidden = true,
        },
      },
    })

    -- Cargar el sorter nativo si está compilado (si no, silently usa el de Lua).
    pcall(require("telescope").load_extension, "fzf")
  end,
}
