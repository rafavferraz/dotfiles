#!/bin/bash

echo "=== Configuring fish shell ==="
FISH_PATH="$(which fish)"
if [ -n "$FISH_PATH" ] && ! grep -q "$FISH_PATH" /etc/shells; then
    echo "$FISH_PATH" | sudo tee -a /etc/shells
fi
if [ -n "$FISH_PATH" ] && [ "$SHELL" != "$FISH_PATH" ]; then
    sudo chsh -s "$FISH_PATH" "$(id -un)" || echo "Warning: could not change the default shell, continuing"
fi
