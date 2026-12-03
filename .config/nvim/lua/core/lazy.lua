-- Bootstrap de lazy.nvim: clona lazy.nvim si no está y carga los specs de
-- lua/plugins/ (un archivo por plugin).
--
-- Se carga al final del arranque (ver init.lua): los plugins heredan las
-- opciones ya aplicadas, incluido el mapleader.

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = {
    { import = "plugins" },
  },
  defaults = { lazy = true, version = false },
  install = { colorscheme = { "teide" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  -- Sin plugins que requieran luarocks/hererocks: desactivarlo para evitar
  -- el aviso de checkhealth.
  rocks = { enabled = false },
  -- No cargar plugins del runtime que no usamos (netrw, tar, zip...):
  -- se ahorran ~2-3 ms de sourcing al arranque. netrw queda desactivado
  -- porque neo-tree hace hijack de las acciones de archivo.
  performance = {
    reset_packpath = true,
    rtp = {
      reset = true,
      disabled_plugins = {
        "gzip",
        "matchit",
        "matchparen",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
