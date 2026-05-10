#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }

echo "Enabling 10% canary traffic to green/v2..."
kubectl apply -f "${ROOT_DIR}/manifests/ingress/canary-ingress.yaml"

echo "Canary is enabled."
echo "Note: canary-weight is probabilistic. Small curl tests may not show exactly 10%."
