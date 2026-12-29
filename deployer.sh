#!/bin/sh
INTERVAL="${INTERVAL:-300}"
STATE="${STATE:-/state}"
ACCEPT="application/vnd.oci.image.index.v1+json, application/vnd.docker.distribution.manifest.list.v2+json, application/vnd.oci.image.manifest.v1+json, application/vnd.docker.distribution.manifest.v2+json"

latest_digest() {
  TOKEN=$(curl -fsS "https://ghcr.io/token?scope=repository:$1:pull" \
    | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
  curl -fsSI -H "Authorization: Bearer $TOKEN" -H "Accept: $ACCEPT" \
    "https://ghcr.io/v2/$1/manifests/latest" \
    | tr -d '\r' | sed -n 's/^[Dd]ocker-[Cc]ontent-[Dd]igest: //p'
}

check() {
  IMAGE="${1%%=*}"
  WEBHOOK="${1#*=}"
  FILE="$STATE/$(echo "$IMAGE" | tr '/' '_')"
  NEW=$(latest_digest "$IMAGE")
  OLD=$(cat "$FILE" 2>/dev/null)

  if [ -z "$NEW" ]; then
    echo "$(date) $IMAGE: could not read digest from GHCR"
  elif [ -z "$OLD" ]; then
    echo "$NEW" > "$FILE"
    echo "$(date) $IMAGE: now watching"
  elif [ "$NEW" != "$OLD" ]; then
    if curl -fsS -o /dev/null -X POST "$WEBHOOK"; then
      echo "$NEW" > "$FILE"
      echo "$(date) $IMAGE: new image, redeployed"
    else
      echo "$(date) $IMAGE: new image, but the webhook failed"
    fi
  fi
}

echo "$(date) deployer started (every ${INTERVAL}s)"
while true; do
  for ENTRY in $WATCH; do check "$ENTRY"; done
  sleep "$INTERVAL"
done