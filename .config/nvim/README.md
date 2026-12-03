# Neovim

Config de Neovim. Estructura por capas: `core` (lo básico de Neovim),
`features` (funcionalidades propias) y `plugins` (specs de lazy.nvim).

```
init.lua                     punto de entrada: core -> core.lazy
lua/
├── core/                    básicos de Neovim (siempre en el arranque)
│   ├── init.lua             bootstrap: options + autocmds + keymaps, y la
│   │                        carga diferida de statusline y LSP
│   ├── options.lua          opciones de Neovim (leader, números, indentación)
│   ├── keymaps.lua          keymaps globales
│   ├── lazy.lua              bootstrap de lazy.nvim
│   ├── autocmds/
│   │   ├── init.lua         carga el resto de autocmds
│   │   ├── lsp.lua          formateo al guardar vía LSP
│   │   ├── yank.lua         highlight del yank
│   │   ├── treesitter.lua   arranque del highlight de treesitter
│   │   └── fmt.lua          black/ruff al guardar (python)
│   └── icons/
│       ├── init.lua          iconos (nombres, git, folders, flechas...)
│       └── kinds.lua         iconos por tipo de completación (blink.cmp)
├── features/                funcionalidades propias
│   ├── lsp/
│   │   ├── init.lua          config de diagnósticos + capabilities
│   │   ├── servers.lua       config por servidor + vim.lsp.enable
│   │   └── keymaps.lua       keymaps buffer-local (LspAttach)
│   ├── statusline/
│   │   ├── init.lua          fachada: API pública + registro de componentes
│   │   ├── setup.lua         arranque, opciones y carga de layout.lua
│   │   ├── api.lua           API pública (color, hl, custom, add...)
│   │   ├── autocmds.lua      autocmds que refrescan la statusline
│   │   ├── redraw.lua        redrawstatus coalescido
│   │   ├── render.lua        secciones + dibujo
│   │   ├── highlights.lua    grupos de color del tema
│   │   ├── modes.lua         nombres y colores por modo
│   │   ├── layout.lua        personalización (qué se muestra)
│   │   └── components/       un archivo por componente
│   └── terminal.lua          terminal inferior (<C-t>)
└── plugins/                  specs de lazy.nvim (uno por plugin)
```

## Orden de carga

1. `core.options` — define `mapleader`; los plugins lo leen al registrarse.
2. `core.autocmds` / `core.keymaps` — autocmds y keymaps globales.
3. `core.lazy` — carga los plugins (al final: heredan las opciones ya aplicadas).

Las features pesadas se cargan diferidas:

- **statusline**: se monta en `UIEnter` (fuera del camino crítico de arranque).
  Los colores se derivan del tema activo y se recalculan en cada `ColorScheme`.
- **LSP**: en `VeryLazy`, o antes si se abre un archivo de un lenguaje con
  servidor configurado.

## Dónde tocar cada cosa

| Quiero cambiar...                    | Archivo                                  |
| ------------------------------------ | ---------------------------------------- |
| opciones de Neovim                   | `lua/core/options.lua`                   |
| keymaps globales                     | `lua/core/keymaps.lua`                   |
| un autocmd                           | `lua/core/autocmds/<tema>.lua`           |
| servidores de LSP                    | `lua/features/lsp/servers.lua`           |
| keymaps del LSP                      | `lua/features/lsp/keymaps.lua`           |
| qué muestra la statusline            | `lua/features/statusline/layout.lua`     |
| opciones de un plugin                | `lua/plugins/<plugin>.lua`               |

## Notas

- Los specs de `lua/plugins/` se importan automáticamente (`import = "plugins"`
  en `core/lazy.lua`): un archivo por plugin, plano, sin subdirectorios.
- Los plugins con `keys` registran sus keymaps al cargarse (lazy); los
  keymaps que no dependen de ningún plugin van en `core/keymaps.lua`.
- `core/icons` es la única fuente de iconos: los referencian neo-tree,
  blink.cmp, los diagnósticos, etc.
