# Dotfiles

Configuración personal de Linux (Arch/CachyOS) para Hyprland, Quickshell, Neovim,
terminales, shell y wallpapers.

## Contenido

| Ruta | Descripción |
| --- | --- |
| `.config/alacritty/` | Terminal Alacritty y tema Material |
| `.config/fish/` | Configuración de Fish |
| `.config/ghostty/` | Terminal Ghostty |
| `.config/hypr/` | Hyprland (config, ajustes, tema Mocha) |
| `.config/nvim/` | Neovim (init.lua, plugins y statusline propios) |
| `.config/quickshell/` | Shell de escritorio en QML (barra, paneles, OSD…) |
| `.config/starship.toml` | Prompt Starship |
| `.config/tmux/` | Configuración de tmux |
| `.wall/` | Wallpapers usados por Quickshell |

Las configuraciones de shell (`~/.zshrc`, `~/.p10k.zsh`, `~/.bashrc` y
`~/.bash_profile`) no se versionan en este repositorio.

## Instalación

El repositorio debe estar clonado en `~/.dotfiles`, ya que algunas rutas
(por ejemplo el directorio de wallpapers de Quickshell) apuntan ahí.

```bash
git clone <URL_DEL_REPO> ~/.dotfiles
cd ~/.dotfiles
./install.sh
```

`install.sh` crea symlinks desde `$HOME` hacia los archivos del repositorio.
Si ya existe un archivo real en el destino, lo mueve antes a
`~/.dotfiles-backup/<fecha>/` para no perder nada.

## Dependencias principales

- `git`, `zsh`, `fish`, `tmux`
- `hyprland`, `quickshell`, `hypridle`, `hyprlock`
- `alacritty` / `ghostty`
- `neovim` (LazyVim-style, los plugins se instalan al abrir `nvim`)
- `starship`, `powerlevel10k`
- Fuentes: `Segoe UI` y `Material Symbols Rounded`

## Notas

- `~/.zshrc` carga la configuración de CachyOS
  (`/usr/share/cachyos-zsh-config/cachyos-config.zsh`); en otra distro ajusta esa línea.
- Los wallpapers viven en `.wall/` dentro del repo y Quickshell los lee desde
  `$HOME/.dotfiles/.wall`.
- Tras instalar, abre una sesión nueva o ejecuta `exec zsh`.

## Publicar en GitHub

```bash
git add .
git commit -m "Dotfiles iniciales"
git remote add origin git@github.com:<usuario>/<repo>.git
git branch -M main
git push -u origin main
```
