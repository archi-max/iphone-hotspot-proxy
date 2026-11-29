#!/bin/sh
# iPhone setup. Run inside iSH:  sh iphone-hotspot-proxy/iphone/install.sh
# Copyright (c) 2026 archi-max. MIT License.
set -e
cd "$(dirname "$0")"

echo "Installing tools (this can take a few minutes in iSH)..."
apk add build-base

echo "Building the proxy..."
gcc -O2 -Wno-unknown-pragmas -o /usr/local/bin/microsocks-udp microsocks-udp/*.c -lpthread
install -m 755 phoneproxy /usr/local/bin/
ln -sf /usr/local/bin/phoneproxy /usr/local/bin/phoneproxy-start
ln -sf /usr/local/bin/phoneproxy /usr/local/bin/phoneproxy-stop

grep -q "phoneproxy: each time" /root/.profile 2>/dev/null || cat profile-snippet >> /root/.profile
grep -q "phoneproxy" /etc/motd 2>/dev/null || printf '\nPhone proxy: type  phoneproxy  to turn it on,  phoneproxy status  to check it,  phoneproxy help  for more.\n\n' >> /etc/motd

echo
echo "Optional one-tap button: a Shortcuts button that turns the proxy on for you."
echo "It needs a small SSH server that starts each time iSH opens. Only the phone"
echo "itself can reach it (not your Mac, the hotspot or the internet), and it"
echo "only accepts the shortcut's key, never a password."
printf "Set up the button? [y/N] "
read -r answer
case "$answer" in
  y|Y|yes)
    apk add openssh
    ssh-keygen -A >/dev/null
    sed -i 's/^root:!/root:*/' /etc/shadow        # allow key login for root (no password is set)
    mkdir -p /root/.ssh && chmod 700 /root/.ssh
    touch /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
    touch /etc/phoneproxy-button
    echo "Button ready on the phone side. Finish the steps in the README." ;;
  *)
    rm -f /etc/phoneproxy-button
    pkill -f "sshd -p 2222" 2>/dev/null || true
    echo "No button. (Run this installer again to change your mind.)" ;;
esac

sh /root/.profile
/usr/local/bin/phoneproxy
echo "Done. Next time, just open iSH and type: phoneproxy"
