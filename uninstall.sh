#!/bin/bash

# Determine installation location based on user
if [ "$(id -u)" -eq 0 ]; then
    APP_DIR="/opt/enigmer"
    BIN_DIR="/usr/local/bin"
    echo "Uninstalling system-wide installation from $APP_DIR"
else
    APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/enigmer"
    BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
    echo "Uninstalling user installation from $APP_DIR"
fi

# Check if installation exists
if [ ! -d "$APP_DIR" ]; then
    echo "Installation not found at $APP_DIR"
    exit 1
fi

# Ask for confirmation
read -p "Are you sure you want to uninstall enigmer? (y/N): " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Uninstallation cancelled."
    exit 0
fi

# Remove the application directory
echo "Removing application directory: $APP_DIR"
rm -rf "$APP_DIR"

# Remove launcher scripts
if [ -f "$BIN_DIR/enigmer" ]; then
    echo "Removing launcher: $BIN_DIR/enigmer"
    rm "$BIN_DIR/enigmer"
fi

if [ -f "$BIN_DIR/decrypter" ]; then
    echo "Removing launcher: $BIN_DIR/decrypter"
    rm "$BIN_DIR/decrypter"
fi

echo "Uninstallation complete."