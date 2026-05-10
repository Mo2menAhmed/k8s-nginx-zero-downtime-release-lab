#!/usr/bin/env bash
set -euo pipefail

CLUSTER_NAME="k8s-nginx-zero-downtime-release-lab"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIND_CONFIG="${SCRIPT_DIR}/../kind/kind-config.yaml"

command -v docker >/dev/null 2>&1 || { echo "docker is required but not installed." >&2; exit 1; }
command -v kind >/dev/null 2>&1 || { echo "kind is required but not installed." >&2; exit 1; }
command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }
command -v ss >/dev/null 2>&1 || { echo "ss is required but not installed. Install iproute2." >&2; exit 1; }

docker info >/dev/null 2>&1 || {
  echo "Docker is not reachable. Start Docker Desktop and enable WSL2 integration, or start Docker Engine." >&2
  exit 1
}

if kind get clusters | grep -qx "$CLUSTER_NAME"; then
  echo "Cluster '$CLUSTER_NAME' already exists. Skipping creation."
  kubectl config use-context "kind-${CLUSTER_NAME}" >/dev/null
  echo "kubectl context set to kind-${CLUSTER_NAME}."
  exit 0
fi

for port in 80 443; do
  if ss -tuln | grep -qE "(^|[[:space:]])127\\.0\\.0\\.1:${port}([[:space:]]|$)|(^|[[:space:]])0\\.0\\.0\\.0:${port}([[:space:]]|$)"; then
    echo "Host port ${port} is already in use. Free it and rerun this script." >&2
    exit 1
  fi
done

echo "Creating kind cluster '$CLUSTER_NAME' with localhost ports 80 and 443..."
kind create cluster --name "$CLUSTER_NAME" --config "$KIND_CONFIG"

echo "Waiting for the control-plane node to be ready..."
kubectl wait --for=condition=Ready "node/${CLUSTER_NAME}-control-plane" --timeout=120s

echo "Cluster '$CLUSTER_NAME' is ready."
