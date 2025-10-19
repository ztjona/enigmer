#!/bin/bash

# Detect distro 
if [ -f /etc/os-release ]; then
    . /etc/os-release
    distro=$ID
else
    echo "Cannot detect the distribution."
    exit 1
fi
echo "Detected distro: $distro"

# Install only dependencies needed for creating a Python virtualenv
case "$distro" in
    "ubuntu" | "debian" | "kali")
        echo "Installing python3-venv for $distro"
        sudo apt-get update
        sudo apt-get install -y python3 python3-venv
        ;;
    "fedora")
        echo "Installing python3 and python3-virtualenv for Fedora"
        sudo dnf install -y python3 python3-virtualenv
        ;;
    "arch")
        echo "Installing python and python-virtualenv for Arch"
        sudo pacman -S --noconfirm python python-virtualenv
        ;;
    *)
        echo "Unsupported distro"
        exit 1
        ;;
esac

# Determine installation target: system-wide (root) or per-user (no sudo)
if [ "$(id -u)" -eq 0 ]; then
    APP_DIR="/opt/enigmer"
    BIN_DIR="/usr/local/bin"
    echo "Installing system-wide into $APP_DIR and linking in $BIN_DIR"
else
    APP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/enigmer"
    BIN_DIR="${XDG_BIN_HOME:-$HOME/.local/bin}"
    echo "Installing for current user into $APP_DIR and linking in $BIN_DIR"
fi

# Create installation directory and copy project files
mkdir -p "$APP_DIR"
cp -r . "$APP_DIR/"

# Create Python virtual environment inside the app directory
python3 -m venv "$APP_DIR/venv"

# Activate the virtual environment and install Python dependencies
source "$APP_DIR/venv/bin/activate"
pip install --upgrade pip
pip install -r "$APP_DIR/requirements.txt"

# Deactivate the virtual environment
deactivate

# Ensure bin dir exists and create a launcher that uses the venv's python
mkdir -p "$BIN_DIR"
cat > "$BIN_DIR/enigmer" <<EOF
#!/usr/bin/env bash
APP_DIR="$APP_DIR"
exec "\$APP_DIR/venv/bin/python" "\$APP_DIR/enigmer.py" "\$@"
EOF
chmod +x "$BIN_DIR/enigmer"

cat > "$BIN_DIR/decrypter" <<EOF
#!/usr/bin/env bash
APP_DIR="$APP_DIR"
exec "\$APP_DIR/venv/bin/python" "\$APP_DIR/decrypter.py" "\$@"
EOF
chmod +x "$BIN_DIR/decrypter"


echo "Installation complete. Ensure $BIN_DIR is in your PATH. Run: enigmer"
