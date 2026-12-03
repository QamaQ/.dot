-- Opciones globales de Neovim.
--
-- Se aplica antes que cualquier plugin: define el leader (los plugins leen
-- vim.g.mapleader al registrarse) y prepara el comportamiento de edición.

-- Set <space> as leader (must happen before other plugins loaded)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Desactivar proveedores externos no utilizados para limpiar :checkhealth.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- Absolute line numbers (relativenumber is off on purpose: absolute cursor
-- line reads better next to the file-info component in the statusline).
-- Toggle the column per window with <leader>n (core/keymaps.lua).
vim.o.relativenumber = false
vim.o.number = false

-- Case-insensitive searching unless we use capital letters
vim.o.ignorecase = true
vim.o.smartcase = true

-- Sync vim and system clipboards
vim.schedule(function()
  if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
    vim.g.clipboard = "osc52"
    vim.opt.clipboard = ""
  else
    vim.opt.clipboard = "unnamedplus"
  end
end)
-- Raise dialog if you close unsaved buffer (prevent mistakes)
vim.o.confirm = true

-- Disable swap files to prevent annoying errors
vim.opt.swapfile = false

-- Snappy escape
vim.o.ttimeoutlen = 1

vim.o.signcolumn = 'yes' -- make lsp warnings not widen the gutter
vim.o.wrap = false
-- `cmdheight` se quitó: desde 0.10 Neovim lo fuerza a 1 y el `set` es un
-- no-op silencioso.

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
-- Sin esto, sw/ts=2 no sirven de nada: los buffers se guardan con tabs
-- duros. Debe declararse junto a shiftwidth para que la indentación de 2
-- espacios sea real.
vim.opt.expandtab = true
vim.opt.softtabstop = 2

vim.opt.fillchars:append({ eob = " " })

-- Persist undo between sessions
vim.opt.undofile = true
vim.opt.undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(vim.opt.undodir:get()[1], "p")

-- Faster LSP/diagnostic updates
vim.o.updatetime = 200

-- Keep cursor away from edges
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8

-- Live preview for substitutions
vim.opt.inccommand = "split"
require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = {
      [""] = "msg",
      empty = "cmd",
      bufwrite = "msg",
      confirm = "cmd",
      emsg = "pager",
      echo = "msg",
      echomsg = "msg",
      echoerr = "pager",
      completion = "cmd",
      list_cmd = "pager",
      lua_error = "pager",
      lua_print = "msg",
      progress = "pager",
      rpc_error = "pager",
      quickfix = "msg",
      search_cmd = "cmd",
      search_count = "cmd",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      shell_ret = "msg",
      undo = "msg",
      verbose = "pager",
      wildlist = "cmd",
      wmsg = "msg",
      typed_cmd = "cmd",
    },
    cmd = { height = 0.5 },
    dialog = { height = 0.5 },
    msg = { height = 0.3, timeout = 5000 },
    pager = { height = 0.5 },
  },
})

-- Ventana de mensajes de ui2: usa NormalFloat, que suele tener un fondo
-- sólido. La hacemos transparente mapeando Normal a un grupo sin bg y
-- conservando los grupos que ui2 ya oculta (Search/CurSearch/IncSearch).
local ui2_group = vim.api.nvim_create_augroup("my.ui2.transparent", { clear = true })

local function define_ui2_msg_hl()
  local float = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
  local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
  vim.api.nvim_set_hl(0, "Ui2Msg", {
    fg = float.fg or normal.fg,
    ctermfg = float.ctermfg or normal.ctermfg,
    bg = "NONE",
  })
end

define_ui2_msg_hl()

vim.api.nvim_create_autocmd("ColorScheme", {
  group = ui2_group,
  callback = define_ui2_msg_hl,
})

vim.api.nvim_create_autocmd("FileType", {
  group = ui2_group,
  pattern = "msg",
  callback = function()
    local win = vim.api.nvim_get_current_win()
    -- Solo la ventana flotante de ui2.
    if vim.api.nvim_win_get_config(win).relative == "" then
      return
    end
    vim.wo[win].winhighlight = "Normal:Ui2Msg,Search:,CurSearch:,IncSearch:"
  end,
})
