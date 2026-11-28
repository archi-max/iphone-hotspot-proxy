#!/bin/bash
# Removes the Mac background helper. Your settings in ~/.config/phoneproxy are kept.
# Copyright (c) 2026 archi-max. MIT License.
sudo launchctl bootout system/local.phoneproxy 2>/dev/null || true
sudo rm -f /Library/LaunchDaemons/local.phoneproxy.plist /usr/local/sbin/phoneproxy-auto
echo "Removed. (mihomo itself can be removed with: brew uninstall mihomo)"
