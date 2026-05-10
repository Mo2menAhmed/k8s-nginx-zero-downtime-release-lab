#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }
command -v curl >/dev/null 2>&1 || { echo "curl is required but not installed." >&2; exit 1; }

echo "Deploying blue/v1 as the initial stable production version..."
kubectl apply -f "${ROOT_DIR}/manifests/namespace.yaml"
kubectl apply -f "${ROOT_DIR}/manifests/apps/blue-app.yaml"
kubectl apply -f "${ROOT_DIR}/manifests/services/blue-service.yaml"
kubectl apply -f "${ROOT_DIR}/manifests/services/stable-service.yaml"
kubectl apply -f "${ROOT_DIR}/manifests/ingress/stable-ingress.yaml"

echo "Waiting for blue/v1 to become ready..."
kubectl -n release-lab rollout status deployment/release-blue --timeout=180s

echo "Confirming release-stable points to blue..."
kubectl -n release-lab patch service release-stable --type merge -p '{"spec":{"selector":{"app":"release-demo","track":"blue"}}}'

echo "Initial route check:"
curl -s --resolve release.local:80:127.0.0.1 http://release.local/
