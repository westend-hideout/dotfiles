#!/bin/sh
# Install the Neovim plugins listed in nvim/init.lua with lazy.nvim.
# init.lua clones lazy.nvim on its first start, and "Lazy! install" only
# installs missing plugins, so it is safe to run every time.
set -eu
# shellcheck source=../lib/common.sh
. "$(dirname -- "$0")/../lib/common.sh"

LAZY_DIR="$HOME/.local/share/nvim/lazy"
# Left over from vim-plug, which was used before lazy.nvim.
OLD_PLUG_PATH="$HOME/.local/share/nvim/site/autoload/plug.vim"
OLD_PLUGGED_DIR="$HOME/.config/nvim/plugged"

if ! command -v nvim >/dev/null 2>&1; then
    if is_check; then
        differs "nvim is not installed"
    else
        warn "nvim is not installed, skipped"
    fi
    finish
fi

if is_check; then
    [ ! -e "$OLD_PLUG_PATH" ] || differs "$OLD_PLUG_PATH is left over from vim-plug (will be removed)"
    [ ! -e "$OLD_PLUGGED_DIR" ] || differs "$OLD_PLUGGED_DIR is left over from vim-plug (will be removed)"
    if [ ! -d "$LAZY_DIR/lazy.nvim" ]; then
        differs "lazy.nvim is not installed in $LAZY_DIR"
    else
        ok "nvim plugins"
    fi
    finish
fi

if [ -e "$OLD_PLUG_PATH" ]; then
    rm "$OLD_PLUG_PATH"
    done_ "removed $OLD_PLUG_PATH"
fi
if [ -e "$OLD_PLUGGED_DIR" ]; then
    rm -rf "$OLD_PLUGGED_DIR"
    done_ "removed $OLD_PLUGGED_DIR"
fi

nvim --headless "+Lazy! install" +qa
done_ "nvim plugins"

finish
