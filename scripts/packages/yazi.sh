#!/bin/bash

if ! command -v yazi &>/dev/null; then
    echo "=== Installing yazi ==="
    YAZI="yazi-$(uname -m)-unknown-linux-gnu"
    curl -fLo /tmp/yazi.zip "https://github.com/sxyazi/yazi/releases/latest/download/$YAZI.zip"
    unzip -o /tmp/yazi.zip -d /tmp/yazi
    sudo mv "/tmp/yazi/$YAZI/yazi" "/tmp/yazi/$YAZI/ya" /usr/local/bin/
    rm -rf /tmp/yazi /tmp/yazi.zip
fi

echo "=== Installing yazi flavor ==="
if command -v ya &>/dev/null; then
    ya pkg add bennyyip/gruvbox-dark || true
fi
