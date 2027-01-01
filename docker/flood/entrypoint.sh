#!/bin/bash

set -e

FLOOD_URL="http://127.0.0.1:3000"
RTORRENT_HOST="rtorrent-standalone"
RUN_DIR="/data/flood"
DOWNLOAD_PATH="/srv/rtorrent/download"

prepare_folders() {
  echo "Create folders if not exists"
  mkdir -p "$RUN_DIR" "$DOWNLOAD_PATH/series" "$DOWNLOAD_PATH/films"

  echo "Ensure correct permissions"
  chown -R "$USER_UID":"$USER_GID" /data "$DOWNLOAD_PATH/series" "$DOWNLOAD_PATH/films"
}

# Print the authentication status once the API answers.
# "initialUser" is true as long as no account exists.
wait_for_flood() {
  for _ in $(seq 1 60); do
    if curl -s "$FLOOD_URL/api/auth/verify"; then
      return 0
    fi
    sleep 1
  done

  echo "Error: Flood did not start." >&2
  return 1
}

register_first_user() {
  if [ -z "$FLOOD_ADMIN_USERNAME" ] || [ -z "$FLOOD_ADMIN_PASSWORD" ]; then
    echo "Error: FLOOD_ADMIN_USERNAME and FLOOD_ADMIN_PASSWORD must be set in .env." >&2
    return 1
  fi

  echo "Creating the first user: $FLOOD_ADMIN_USERNAME"

  # jq escapes special characters, and stdin keeps the password out of the process list
  jq -n \
    --arg host "$RTORRENT_HOST" \
    '{
      username: env.FLOOD_ADMIN_USERNAME,
      password: env.FLOOD_ADMIN_PASSWORD,
      client: {
        client: "rTorrent",
        type: "tcp",
        version: 1,
        host: $host,
        port: 16891
      },
      level: 10
    }' | curl -sS --fail-with-body -o /dev/null -XPOST "$FLOOD_URL/api/auth/register?cookie=false" \
      -H 'Content-Type: application/json' \
      --data-binary @-
}

# Flood lets anybody register the first account while its database is empty,
# so it only listens on the loopback interface until an account exists.
ensure_user_exists() {
  flood --host 127.0.0.1 --port 3000 --rundir "$RUN_DIR" --allowedpath "$DOWNLOAD_PATH" &
  flood_pid=$!

  status=$(wait_for_flood)

  if [ "$(echo "$status" | jq -r '.initialUser')" == "true" ]; then
    register_first_user
  fi

  kill "$flood_pid"
  wait "$flood_pid" || true
}

prepare_folders
ensure_user_exists

echo "Starting Flood..."
exec flood --host 0.0.0.0 --port 3000 --rundir "$RUN_DIR" --allowedpath "$DOWNLOAD_PATH"
