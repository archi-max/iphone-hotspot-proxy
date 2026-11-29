#!/bin/sh
# Optional: set up the one-tap Shortcuts button. Run inside iSH:
#   sh iphone-hotspot-proxy/iphone/button-setup.sh
# This turns on SSH (port 2222, key login only, no passwords) so the
# shortcut can start the proxy. Undo with: sh .../button-setup.sh remove
# Copyright (c) 2026 archi-max. MIT License.
set -e
if [ "$1" = "remove" ]; then
  rm -f /etc/phoneproxy-button
  pkill -f "sshd -p 2222" 2>/dev/null || true
  echo "Button turned off and SSH stopped."
  exit 0
fi
apk add openssh
ssh-keygen -A >/dev/null
sed -i 's/^root:!/root:*/' /etc/shadow        # allow key login for root (no password is set)
mkdir -p /root/.ssh && chmod 700 /root/.ssh
touch /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
touch /etc/phoneproxy-button
sh /root/.profile
echo "SSH is on. Now add your shortcut's key (see the README), and the button will work."
