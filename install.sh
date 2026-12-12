#!/usr/bin/env bash

set -Eeuo pipefail

if [[ $EUID -ne 0 ]]; then
	echo "Please run it as sudo"
	exit 1
fi

APP="welcome"
INSTALL_DIR="/usr/local/bin"
DATA_DIR="/usr/local/share/$APP"
REAL_USER="${SUDO_USER:-$USER}"
REAL_HOME=$(getent passwd "$REAL_USER" | cut -d: -f6)
PROFILE_FILE="${REAL_HOME}/.profile"
rm -rf "$INSTALL_DIR/$APP"
rm -rf "$DATA_DIR"

mkdir -p "$INSTALL_DIR" "$DATA_DIR"
cp -r ./README.md "$DATA_DIR"
cp -r ./themes "$DATA_DIR"
cp ./welcome.conf "$DATA_DIR"
install -m 0755 "./bin/$APP" "$INSTALL_DIR/$APP"

touch "$PROFILE_FILE"
if ! grep -qxF "${INSTALL_DIR}/${APP}" "$PROFILE_FILE"; then
	echo "$INSTALL_DIR/${APP}" >> "$PROFILE_FILE"
fi
touch "$REAL_HOME/.hushlogin"
chown "$REAL_USER:" "$PROFILE_FILE" "$REAL_HOME"/.hushlogin
echo "Installed"

