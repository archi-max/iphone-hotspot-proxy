#!/bin/bash
# Mac setup. Run from the repo folder:  bash mac/install.sh
# Copyright (c) 2026 archi-max. MIT License.
set -e
cd "$(dirname "$0")"

command -v brew >/dev/null || { echo "Please install Homebrew first: https://brew.sh"; exit 1; }
brew list mihomo >/dev/null 2>&1 || brew install mihomo
MIHOMO="$(brew --prefix)/bin/mihomo"
CONF_DIR="$HOME/.config/phoneproxy"

mkdir -p "$CONF_DIR"
if [ -f "$CONF_DIR/config.yaml" ]; then
  echo "Keeping your existing $CONF_DIR/config.yaml"
else
  cp config.yaml "$CONF_DIR/config.yaml"
fi
# Local status feature for the menu bar app and the phoneproxy command (this Mac only).
if ! grep -q '^external-controller:' "$CONF_DIR/config.yaml"; then
  printf '\nexternal-controller: 127.0.0.1:9097\nsecret: "%s"\n' "$(openssl rand -hex 16)" >> "$CONF_DIR/config.yaml"
fi
chmod 600 "$CONF_DIR/config.yaml"
"$MIHOMO" -t -d "$CONF_DIR" >/dev/null

echo "Installing the background helper (asks for your Mac password)..."
TMP="$(mktemp)"
sed -e "s#__CONF_DIR__#$CONF_DIR#" -e "s#__MIHOMO__#$MIHOMO#" phoneproxy-auto > "$TMP"
sudo install -d -o root -g wheel -m 755 /usr/local/sbin
sudo install -o root -g wheel -m 755 "$TMP" /usr/local/sbin/phoneproxy-auto
sudo install -o root -g wheel -m 644 local.phoneproxy.plist /Library/LaunchDaemons/local.phoneproxy.plist
rm -f "$TMP"
sudo launchctl bootout system/local.phoneproxy 2>/dev/null || true
sudo launchctl bootstrap system /Library/LaunchDaemons/local.phoneproxy.plist
sudo install -m 755 phoneproxy /usr/local/bin/phoneproxy
sudo launchctl kickstart -k system/local.phoneproxy 2>/dev/null || true

echo "Building the menu bar app..."
bash app/build.sh

echo "Done. Your Mac now uses the phone proxy whenever it's on your iPhone hotspot."
echo "Check it any time: the Hotspot Proxy icon in the menu bar, or run: phoneproxy"
