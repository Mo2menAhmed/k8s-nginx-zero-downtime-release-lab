#!/usr/bin/env bash
set -euo pipefail

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl is required but not installed." >&2; exit 1; }

echo "Rolling stable production traffic back to blue/v1..."
kubectl -n release-lab patch service release-stable --type merge -p '{"spec":{"selector":{"app":"release-demo","track":"blue"}}}'

echo "Removing canary ingress during rollback..."
kubectl -n release-lab delete ingress release-green-canary --ignore-not-found

echo "Waiting for blue pods to be ready..."
kubectl -n release-lab wait --for=condition=Ready pod -l app=release-demo,track=blue --timeout=120s

echo "Rollback route check:"
curl -s --resolve release.local:80:127.0.0.1 http://release.local/
