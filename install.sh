#!/usr/bin/env bash
# Instala los dotfiles creando symlinks desde este repositorio hacia $HOME.
# Uso: ./install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

link() {
    local src="$1" dest="$2" rel
    mkdir -p "$(dirname "$dest")"

    if [ -L "$dest" ] && [ "$(readlink "$dest")" = "$src" ]; then
        info "ya enlazado: $dest"
        return
    fi

    if [ -e "$dest" ] || [ -L "$dest" ]; then
        rel="${dest#"$HOME"/}"
        mkdir -p "$BACKUP/$(dirname "$rel")"
        mv "$dest" "$BACKUP/$rel"
        warn "respaldo: $dest -> $BACKUP/$rel"
    fi

    ln -s "$src" "$dest"
    info "enlazado: $dest -> $src"
}

info "Instalando dotfiles desde $DOTFILES"

# Archivos del home
for file in .zshrc .p10k.zsh .bashrc .bash_profile; do
    [ -e "$DOTFILES/$file" ] && link "$DOTFILES/$file" "$HOME/$file"
done

# Entradas de ~/.config
shopt -s nullglob
for entry in "$DOTFILES"/.config/*; do
    link "$entry" "$HOME/.config/$(basename "$entry")"
done
shopt -u nullglob

info "Listo. Reinicia tu shell o abre una sesión nueva."
if [ -d "$BACKUP" ]; then
    info "Respaldos anteriores en: $BACKUP"
fi
