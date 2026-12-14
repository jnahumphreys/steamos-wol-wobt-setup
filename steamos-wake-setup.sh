#!/bin/bash
# SteamOS wake setup
#  1. Wake-on-LAN on the wired ethernet connection
#  2. Bluetooth wake from Sleep (e.g. a controller home button)
#
# Before running: set a sudo password with `passwd` (fresh installs have none).
# Run in Desktop Mode > Konsole:  bash steamos-wake-setup.sh

set -euo pipefail

echo "== Wake-on-LAN =="
CONN=$(nmcli -t -f NAME,TYPE connection show | awk -F: '$2=="802-3-ethernet"{print $1; exit}')
IFACE=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2=="ethernet"{print $1; exit}')

if [[ -z "$CONN" || -z "$IFACE" ]]; then
  echo "No wired connection found. Plug in ethernet and run again."
  exit 1
fi

sudo nmcli connection modify "$CONN" 802-3-ethernet.wake-on-lan magic
sudo nmcli connection up "$CONN" >/dev/null

echo "Connection: $CONN ($IFACE)"
echo "WoL setting: $(nmcli -g 802-3-ethernet.wake-on-lan connection show "$CONN")"
echo "Wake allowed: $(cat /sys/class/net/$IFACE/device/power/wakeup)"
echo "MAC: $(cat /sys/class/net/$IFACE/address)"
echo "IP/mask: $(ip -4 -o addr show "$IFACE" | awk '{print $4}')"

echo
echo "== Bluetooth wake =="
BTDEV=/sys/class/bluetooth/hci0/device/..

if [[ ! -e /sys/class/bluetooth/hci0 ]]; then
  echo "No Bluetooth adapter found. Skipping."
  exit 0
fi

V=$(cat $BTDEV/idVendor)
P=$(cat $BTDEV/idProduct)
echo "ACTION==\"add\", SUBSYSTEM==\"usb\", ATTR{idVendor}==\"$V\", ATTR{idProduct}==\"$P\", ATTR{power/wakeup}=\"enabled\"" \
  | sudo tee /etc/udev/rules.d/90-bt-wake.rules >/dev/null
echo enabled | sudo tee $BTDEV/power/wakeup >/dev/null

echo "Adapter: $V:$P"
echo "Wake allowed: $(cat $BTDEV/power/wakeup)"

echo
echo "Done. Pair your Bluetooth controller again if this is a fresh install."
