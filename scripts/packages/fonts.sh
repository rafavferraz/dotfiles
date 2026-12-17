#!/bin/bash

echo "=== Installing fonts ==="
FONT_DIR=~/.local/share/fonts
mkdir -p "$FONT_DIR"
curl -fLo /tmp/JetBrainsMono.tar.xz \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
tar xf /tmp/JetBrainsMono.tar.xz -C "$FONT_DIR"
rm -f /tmp/JetBrainsMono.tar.xz
fc-cache -f
