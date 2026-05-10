#!/usr/bin/env bash
set -euo pipefail

REQUESTS="${REQUESTS:-100}"
HOST="${HOST:-release.local}"
URL="http://${HOST}/"

command -v curl >/dev/null 2>&1 || { echo "curl is required but not installed." >&2; exit 1; }

blue_count=0
green_count=0
other_count=0

echo "Sending ${REQUESTS} requests to ${URL} using curl --resolve..."

for i in $(seq 1 "$REQUESTS"); do
  response="$(curl -s --max-time 5 --resolve "${HOST}:80:127.0.0.1" "$URL" || true)"

  case "$response" in
    *"BLUE version v1"*)
      blue_count=$((blue_count + 1))
      ;;
    *"GREEN version v2"*)
      green_count=$((green_count + 1))
      ;;
    *)
      other_count=$((other_count + 1))
      ;;
  esac
done

echo
echo "Traffic summary"
echo "---------------"
echo "Total requests: ${REQUESTS}"
echo "Blue/v1:        ${blue_count}"
echo "Green/v2:       ${green_count}"
echo "Other/errors:   ${other_count}"

if [ "$REQUESTS" -gt 0 ]; then
  echo "Green percent:  $((green_count * 100 / REQUESTS))%"
fi

echo
echo "Tip: run REQUESTS=500 bash scripts/06-test-traffic-split.sh for a smoother canary estimate."
