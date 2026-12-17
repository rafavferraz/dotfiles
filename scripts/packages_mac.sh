#!/bin/bash

DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -x /opt/homebrew/bin/brew ]; then
    echo "=== Installing Homebrew ==="
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || exit 1
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

echo "=== Installing packages from Brewfile ==="
brew bundle --no-upgrade --file="$DIR/../Brewfile" || echo "Warning: some packages failed, continuing"

bash "$DIR/packages/yazi.sh"
bash "$DIR/packages/claude.sh"
