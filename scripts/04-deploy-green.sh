#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }

echo "Deploying green/v2 and its service. Public traffic still goes to blue."
kubectl apply -f "${ROOT_DIR}/manifests/apps/green-app.yaml"
kubectl apply -f "${ROOT_DIR}/manifests/services/green-service.yaml"

echo "Waiting for green/v2 to become ready..."
kubectl -n release-lab rollout status deployment/release-green --timeout=180s

echo "Green/v2 is deployed but not receiving release.local traffic yet."
echo "Internal service name: release-green.release-lab.svc.cluster.local"
