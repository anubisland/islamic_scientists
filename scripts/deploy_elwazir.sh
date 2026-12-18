#!/usr/bin/env bash
# Deploy the static site to https://scientists.elwazir.org (self-hosted Caddy).
# No build step: the app is plain HTML/JS. Only runtime files are shipped.
set -euo pipefail
cd "$(dirname "$0")/.."

SLUG=scientists
HOST=ssh.elwazir.org
DEST=/mnt/ZFS/elwazir-apps/www/$SLUG

OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT

cp index.html manifest.json sw.js "$OUT"/
cp -R icons site "$OUT"/
# Never ship dotfiles, source maps, env files or keys.
find "$OUT" \( -name '.*' -o -name '*.map' -o -name '*.env' -o -name '*.pem' -o -name '*.key' \) -prune -exec rm -rf {} +

[[ -f "$OUT/index.html" ]] || { echo "index.html missing; refusing to deploy" >&2; exit 1; }

# mktemp is 0700 and macOS rsync has no --chmod: make everything world-readable for Caddy.
chmod -R u=rwX,go=rX "$OUT"
# Refuse symlinks: they could point outside the staged tree once on the server.
links=$(find "$OUT" -type l)
[ -z "$links" ] || { echo "symlinks in staged output; refusing to deploy:" >&2; echo "$links" >&2; exit 1; }

ssh "$HOST" "mkdir -p '$DEST'"
rsync -az --safe-links --delete-excluded --delete -e ssh "$OUT"/ "$HOST:$DEST/"
# Caddy runs as another user: make everything world-readable.
ssh "$HOST" "chmod -R u=rwX,go=rX '$DEST'"
echo "Deployed to https://$SLUG.elwazir.org/"
