#!/bin/bash
STATE=/run/wifi-watchdog.fail
[ "$(nmcli radio wifi)" = "enabled" ] || exit 0
if nmcli -t -f TYPE,STATE device | grep -q '^wifi:connected$'; then
  rm -f "$STATE"; exit 0
fi
if [ -f "$STATE" ]; then
  logger -t wifi-watchdog "Wi-Fi stuck, restarting NetworkManager"
  rm -f "$STATE"
  systemctl restart NetworkManager
else
  touch "$STATE"
fi
