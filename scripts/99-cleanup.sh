#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="k8s-nginx-zero-downtime-release-lab"

command -v kind >/dev/null 2>&1 || { echo "kind is required but not installed." >&2; exit 1; }

echo "Deleting kind cluster '$CLUSTER_NAME'..."
kind delete cluster --name "$CLUSTER_NAME"

echo "Cleanup complete."
