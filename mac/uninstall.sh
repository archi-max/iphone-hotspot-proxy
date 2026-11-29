#!/bin/bash
# Removes the Mac background helper. Your settings in ~/.config/phoneproxy are kept.
# Copyright (c) 2026 archi-max. MIT License.
sudo launchctl bootout system/local.phoneproxy 2>/dev/null || true
launchctl unload ~/Library/LaunchAgents/local.hotspotproxy.plist 2>/dev/null; rm -f ~/Library/LaunchAgents/local.hotspotproxy.plist; pkill -x HotspotProxy; rm -rf ~/Applications/"Hotspot Proxy.app"; sudo rm -f /usr/local/bin/phoneproxy
sudo rm -f /Library/LaunchDaemons/local.phoneproxy.plist /usr/local/sbin/phoneproxy-auto
echo "Removed. (mihomo itself can be removed with: brew uninstall mihomo)"
