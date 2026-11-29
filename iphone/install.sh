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

sh /root/.profile
/usr/local/bin/phoneproxy
echo "Done. Next time, just open iSH and type: phoneproxy"
