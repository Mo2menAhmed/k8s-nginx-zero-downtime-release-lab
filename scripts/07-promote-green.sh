#!/usr/bin/env bash
set -euo pipefail

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl is required but not installed." >&2; exit 1; }

echo "Promoting green/v2 to stable production..."
kubectl -n release-lab patch service release-stable --type merge -p '{"spec":{"selector":{"app":"release-demo","track":"green"}}}'

echo "Removing canary ingress because green is now stable..."
kubectl -n release-lab delete ingress release-green-canary --ignore-not-found

echo "Waiting for release-stable endpoints to point at green pods..."
kubectl -n release-lab wait --for=condition=Ready pod -l app=release-demo,track=green --timeout=120s

echo "Promotion route check:"
curl -s --resolve release.local:80:127.0.0.1 http://release.local/
