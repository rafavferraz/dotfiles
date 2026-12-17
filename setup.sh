#!/bin/bash
set -e

DIR="$(cd "$(dirname "$0")" && pwd)"

bash "$DIR/scripts/folders.sh"
if [ "$(uname)" = "Darwin" ]; then
    # Mac: Homebrew packages; zsh is already the default shell
    bash "$DIR/scripts/packages_mac.sh"
    eval "$(/opt/homebrew/bin/brew shellenv)"
    bash "$DIR/scripts/auth.sh"
else
    bash "$DIR/scripts/packages.sh"
    bash "$DIR/scripts/auth.sh"
    bash "$DIR/scripts/shell.sh"
fi
bash "$DIR/scripts/dotfiles.sh"

echo "=== Done! ==="
echo "Restart Kitty to apply changes."
echo "Run 'kitty +kitten themes' to pick a theme."
