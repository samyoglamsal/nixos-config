#!/usr/bin/env bash
# Prints "none", "wifi <SSID>", or "eth" for the default-route interface.
iface=$(ip route show default | awk '{print $5; exit}')

if [ -z "$iface" ]; then
    echo none
elif [ -d "/sys/class/net/$iface/wireless" ]; then
    # Terse nmcli output escapes ':' in SSIDs as '\:'; strip the "yes:" prefix and unescape.
    ssid=$(nmcli -t -f ACTIVE,SSID dev wifi | grep -m1 '^yes:' | cut -c5- | sed 's/\\:/:/g')
    echo "wifi ${ssid:-WiFi}"
else
    echo eth
fi
