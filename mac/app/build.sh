#!/bin/bash
# Builds "Hotspot Proxy.app" into ~/Applications. Open it from Spotlight: "Hotspot".
# Copyright (c) 2026 archi-max. MIT License.
set -e
cd "$(dirname "$0")"
APP="$HOME/Applications/Hotspot Proxy.app"
mkdir -p "$APP/Contents/MacOS"
swiftc -O -o "$APP/Contents/MacOS/HotspotProxy" HotspotProxy.swift
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>Hotspot Proxy</string>
  <key>CFBundleDisplayName</key><string>Hotspot Proxy</string>
  <key>CFBundleIdentifier</key><string>local.hotspotproxy</string>
  <key>CFBundleExecutable</key><string>HotspotProxy</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>1.0</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
</dict></plist>
PLIST
codesign --force --sign - "$APP" >/dev/null 2>&1 || true

# Older versions started at login from the menu bar; remove that.
launchctl unload "$HOME/Library/LaunchAgents/local.hotspotproxy.plist" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/local.hotspotproxy.plist"
pkill -x HotspotProxy 2>/dev/null || true
open "$APP"
echo "Built. Open it any time from Spotlight: type \"Hotspot\"."
