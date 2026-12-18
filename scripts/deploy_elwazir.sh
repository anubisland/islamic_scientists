#!/usr/bin/env bash
# Deploy the static site to https://scientists.elwazir.org (self-hosted Caddy).
# No build step: the app is plain HTML/JS. Only runtime files are shipped.
set -euo pipefail
cd "$(dirname "$0")/.."

SLUG=scientists
HOST=admin@ssh.elwazir.org
DEST=/mnt/ZFS/elwazir-apps/www/$SLUG
SSH='ssh -o ProxyCommand="cloudflared access ssh --hostname %h"'

OUT=$(mktemp -d)
chmod 755 "$OUT"
trap 'rm -rf "$OUT"' EXIT

cp index.html manifest.json sw.js "$OUT"/
cp -R icons site "$OUT"/
# Never ship dotfiles, source maps, env files or keys.
find "$OUT" \( -name '.*' -o -name '*.map' -o -name '*.env' -o -name '*.pem' -o -name '*.key' \) -prune -exec rm -rf {} +

[[ -f "$OUT/index.html" ]] || { echo "index.html missing; refusing to deploy" >&2; exit 1; }

eval "$SSH" "$HOST" "mkdir -p '$DEST'"
rsync -az --delete -e "$SSH" "$OUT"/ "$HOST:$DEST/"
# Caddy runs as another user: make everything world-readable.
eval "$SSH" "$HOST" "chmod -R u=rwX,go=rX '$DEST'"
echo "Deployed to https://$SLUG.elwazir.org/"
