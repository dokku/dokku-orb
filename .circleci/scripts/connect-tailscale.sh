#!/bin/sh
# Joins Tailscale without a network device, which CircleCI containers don't have,
# and sends SSH connections for the Dokku server through it.
set -e

VERSION=1.104.4
SHA256=624ea093d47d62cf56f17b8332d74b8decda4a1faa610ebc60a1de334b2b3dc9

wget -q -O /tmp/tailscale.tgz "https://pkgs.tailscale.com/stable/tailscale_${VERSION}_amd64.tgz"
echo "${SHA256}  /tmp/tailscale.tgz" | sha256sum -c -
tar -xzf /tmp/tailscale.tgz -C /tmp
cp "/tmp/tailscale_${VERSION}_amd64/tailscale" "/tmp/tailscale_${VERSION}_amd64/tailscaled" /usr/local/bin/

mkdir -p /var/run/tailscale
nohup tailscaled --tun=userspace-networking --state=mem: >/tmp/tailscaled.log 2>&1 &
for _ in 1 2 3 4 5 6 7 8 9 10; do
  [ -S /var/run/tailscale/tailscaled.sock ] && break
  sleep 1
done

tailscale up \
  --client-id="$TS_CLIENT_ID" \
  --id-token="$(circleci run oidc get --v3 --aud "api.tailscale.com/$TS_CLIENT_ID")" \
  --advertise-tags=tag:ci \
  --hostname=circleci-dokku-orb \
  --timeout=60s

mkdir -p "$HOME/.ssh"
printf '\nHost tailscale.dokku.com\n  ProxyCommand tailscale nc %%h %%p\n' >>"$HOME/.ssh/config"
chmod 600 "$HOME/.ssh/config"
