-- Statusline personalization (lualine.nvim style).
-- Theme colors remain the base; only the attributes you set change.
--
-- Este archivo es el sitio donde se decide QUÉ se ve y DÓNDE: qué
-- componentes van en cada sección, sus colores y los componentes custom.
-- La maquinaria está en features/statusline/init.lua y render.lua.


local stl = require("features.statusline")
local icon = require("core.icons")


-- Palette keys: fg, fg_dark, fg_dim, fg_gutter, blue, green, red, magenta,
-- yellow, teal, green1 (teide, or derived from highlight groups). Overrides
-- using a key follow the theme; hex values stay literal.

-- ===========================================================================
--  LAYOUT
--  Lualine-style sections: lualine_a b c %= x y z
--  Components: "name", a function, or { "name", ...opciones }
-- ===========================================================================

stl.setup({
  sections = {
    lualine_a = {},
    lualine_b = { "recording",
      {
        "file",
        symbols = { modified = icon.small_circle, readonly = "%r" }
      },
      {
        "git",

        symbols = { added = icon.git.added, modified = icon.git.changed, removed = icon.git.removed },
        colored = false
      }, },
    lualine_c = {},
    -- fileinfo (encoding / LF / 2sp) y position (line:col %) quedaron fuera
    -- del layout inicial: para mostrarlos, añádelos a lualine_x/z.
    lualine_x = { "lazy", "lsp_progress", "diagnostics", "lsp" },
    lualine_y = {},
    lualine_z = {},
  },
})

-- ===========================================================================
--  COLORS
-- ===========================================================================

-- Optional: paint the branch (and, with colored = false, the diff) with the
-- accent color. Palette keys follow :colorscheme changes.
-- stl.hl("StGit", { fg = "blue" })

-- Per-component color inside a section (lualine style):
--   lualine_x = { { "git", color = { fg = "blue" } }, "filetype" }

-- ===========================================================================
--  MODE BADGE
-- ===========================================================================

-- Disabled by default: add "mode" to lualine_a to show it.
-- stl.mode({ names = { n = "NOR", i = "INS", v = "VIS", V = "V-LIN" } })
-- stl.mode({ colors = { n = "Teal", i = "Yellow", c = "Orange" },
-- 	add_color = { Orange = "#FF8800" } })
-- stl.mode({ sep = " " })

-- ===========================================================================
--  COMPONENT OPTIONS (defaults per component)
--  Use the table form inside a section: { "name", ...opciones }
-- ===========================================================================
--
--   mode        no options (use stl.mode() above)
--   recording   { recording_symbol = "@", recording_color = "StRec" }
--   file        { path = 0,  -- 0: name, 1: rel to cwd (tilde), 2: absolute,
--                             -- 3: absolute w/ tilde, 4: name + parent
--                 shorting_target = 40,  -- 0 disables; can be a function
--                 file_status = true,
--                 newfile_status = false,
--                 symbols = { modified = "[+]", readonly = "[-]",
--                             unnamed = "[No Name]", newfile = "[New]" } }
--   diagnostics { sections = { "error", "warn", "info", "hint" },
--                 symbols = { error = "", warn = "", info = "", hint = "" },
--                 colored = true,
--                 always_visible = false,
--                 diagnostics_color = {} }
--   lsp         { show_connected_clients = true, icon = "󱘖" }
--   lsp_progress { symbols = { spinner = { "⠋", ... }, done = "✓" },
--                 ignore_lsp = {}, show_done = true }  -- LSP spinner
--   lazy        { show_count = true }  -- lazy.nvim loading spinner
--   git         { symbols = { branch = "", added = "+", modified = "~", removed = "-" },
--                 colored = true, source = "HEAD" }  -- diff vs HEAD; nil = unstaged only
--   filetype    no options (generic fmt/color; group StFT)
--   fileinfo    no options (generic fmt; group StInfo)
--   scrollbar   { symbols = { filled = "█", empty = "░" }, width = 8 }
--   position    { padding = true }
--
-- Example:
--   lualine_x = {
--     { "diagnostics", symbols = { error = "E", warn = "W" } },
--     { "git", symbols = { branch = "  ", added = "A+", removed = "D-" } },
--     "filetype",
--   }

-- ===========================================================================
--  CUSTOM COMPONENTS
-- ===========================================================================

-- Icon + plain text
-- stl.custom({
--   name = "pwd",
--   section = "left",
--   icon = icon.folder.default,
--   text = function()
--     return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
--   end,
--   fg = "fg_dark",
--   bg = "mode",
-- })
-- stl.custom({
-- 	name = "pwd",
-- 	section = "right",
-- 	icon = " ",
-- 	text = function() return vim.fn.fnamemodify(vim.fn.getcwd(), ":t") end,
-- 	hl = "StInfo",
-- })

-- Mode-badge style (colored bg + separator)
-- stl.custom({
-- 	name = "badge_demo",
-- 	section = "left",
-- 	text = "CUSTOM",
-- 	badge = "Magenta",
-- 	sep = " ",
-- })

-- fg colored by the current mode (like the mode badges), fixed/transparent bg
-- stl.custom({
-- 	name = "estado",
-- 	section = "right",
-- 	icon = "●",
-- 	text = "estado",
-- 	fg = "mode",
-- 	bg = "#111111",
-- })

-- Full control render
-- stl.custom({
-- 	name = "rand",
-- 	section = "right",
-- 	render = function()
-- 		local n = math.random(100)
-- 		return "%#StLsp# " .. n .. " %#StText#"
-- 	end,
-- })

-- stl.hl("MyGroup", { fg = "magenta", bg = "fg_gutter" })
-- stl.component("tag", function() return "%#MyGroup# TAG%#StText#" end, "left")
