#!/usr/bin/env bash
set -euo pipefail

MANIFEST_URL="${MANIFEST_URL:-https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.12.1/deploy/static/provider/kind/deploy.yaml}"

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }

echo "Installing community ingress-nginx controller for kind..."
kubectl apply -f "$MANIFEST_URL"

echo "Waiting for ingress-nginx admission jobs to finish..."
kubectl -n ingress-nginx wait --for=condition=complete job/ingress-nginx-admission-create --timeout=180s
kubectl -n ingress-nginx wait --for=condition=complete job/ingress-nginx-admission-patch --timeout=180s

echo "Waiting for ingress-nginx controller to be ready..."
kubectl -n ingress-nginx wait \
  --for=condition=Ready pod \
  -l app.kubernetes.io/component=controller \
  --timeout=300s

echo "ingress-nginx is installed."
