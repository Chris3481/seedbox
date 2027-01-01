#!/bin/bash

rm -f /srv/rtorrent/.session/rtorrent.pid
rm -f /srv/rtorrent/.session/rtorrent.lock

PEER_PORT="${RTORRENT_PEER_PORT:-50000}"
DHT_PORT="${RTORRENT_DHT_PORT:-6882}"

if [ "$ENABLE_VPN" == "true" ]; then
  while ! grep -q 'tun0:' /proc/net/dev; do
    echo "Waiting for vpn connexion"
    sleep 1
  done
fi

# Options are applied in order: the ports must come after the config import
options=(
  -o import=/srv/rtorrent/.rtorrent.rc
  -o "network.listen.port.range.set=${PEER_PORT}-${PEER_PORT}"
  -o "dht.override_port.set=${DHT_PORT}"
  -b 0.0.0.0
)

PUBLIC_IP=$(curl -4 -fsS --max-time 10 --retry 5 --retry-all-errors ifconfig.me)

if [ -n "$PUBLIC_IP" ]; then
  echo "announce rtorrent on IP $PUBLIC_IP"
  options+=(-i "$PUBLIC_IP")
else
  echo "public IP not found, trackers will use the connexion address"
fi

exec rtorrent "${options[@]}"
