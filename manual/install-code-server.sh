#!/usr/bin/env bash
set -euo pipefail

USER_NAME="$(id -un)"
HOME_DIR="$HOME"
CONFIG_DIR="$HOME_DIR/.config/code-server"
CONFIG_FILE="$CONFIG_DIR/config.yaml"

echo "Installing code-server for user: $USER_NAME"
sudo apt-get update
sudo apt-get install -y curl openssl
curl -fsSL https://code-server.dev/install.sh | sudo sh

mkdir -p "$CONFIG_DIR"
chmod 700 "$CONFIG_DIR"

if [ ! -f "$CONFIG_FILE" ]; then
  CODE_SERVER_PASSWORD="$(openssl rand -hex 24)"
  umask 077
  {
    printf '%s\n' 'bind-addr: 127.0.0.1:8080'
    printf '%s\n' 'auth: password'
    printf 'password: %s\n' "$CODE_SERVER_PASSWORD"
    printf '%s\n' 'cert: false'
  } > "$CONFIG_FILE"
  echo
  echo "code-server password (save it securely):"
  echo "$CODE_SERVER_PASSWORD"
else
  echo "Existing configuration preserved: $CONFIG_FILE"
fi

systemctl --user enable --now code-server
loginctl enable-linger "$USER_NAME"

echo
echo "Service status:"
systemctl --user --no-pager status code-server || true
echo
echo "code-server listens on 127.0.0.1:8080"
echo "Use on Mac: ssh -L 8080:127.0.0.1:8080 yc-hw1"
