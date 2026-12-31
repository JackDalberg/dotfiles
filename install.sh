#!/bin/sh
set -eu

REPO_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd -P)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"

mkdir -p "$CONFIG_DIR"

for src in "$REPO_DIR"/config/*; do
	[ -d "$src" ] || continue
	dst="$CONFIG_DIR/$(basename "$src")"

	if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
		continue
	fi

	if [ -e "$dst" ] || [ -L "$dst" ]; then
		if [ -e "$dst.bak" ] || [ -L "$dst.bak" ]; then
			printf 'error: %s and %s.bak both exist; resolve manually\n' "$dst" "$dst" >&2
			exit 1
		fi
		mv "$dst" "$dst.bak"
		printf 'backup: %s -> %s.bak\n' "$dst" "$dst"
	fi

	ln -s "$src" "$dst"
	printf 'linked: %s -> %s\n' "$dst" "$src"
done

zsh_source='[[ -f "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/zshrc" ]] && source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/zshrc"'
if ! grep -Fq '/zsh/zshrc' "$HOME/.zshrc" 2>/dev/null; then
	printf '%s\n' "$zsh_source" >> "$HOME/.zshrc"
	printf 'updated: %s\n' "$HOME/.zshrc"
fi

if [ ! -e "$HOME/.gitconfig" ]; then
	touch "$HOME/.gitconfig"
	printf 'created: %s (set user.name and user.email with git config --global)\n' "$HOME/.gitconfig"
fi

ghostty_mac="$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
if [ -e "$ghostty_mac" ]; then
	printf 'warning: %s shadows %s/ghostty/config.ghostty; remove it so Ghostty reads dotfiles\n' "$ghostty_mac" "$CONFIG_DIR" >&2
fi
