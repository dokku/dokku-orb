#!/bin/sh
# Requests a deployed test app until it gives the expected response, and fails
# if it hasn't after about a minute. HTTPS certificates are verified.
set -e

url="$1"
expected="python/http.server"

if ! command -v curl >/dev/null; then
  apk add --no-cache --upgrade curl libcurl >/dev/null
fi

for _ in 1 2 3 4 5 6 7 8 9 10 11 12; do
  if body="$(curl -fsS --max-time 10 "$url")" && [ "$body" = "$expected" ]; then
    echo "$url responded with: $body"
    exit 0
  fi
  sleep 5
done

echo "$url did not respond with: $expected" >&2
exit 1
