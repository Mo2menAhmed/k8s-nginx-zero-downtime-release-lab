#!/usr/bin/env bash
set -euo pipefail

command -v kubectl >/dev/null 2>&1 || { echo "kubectl is required but not installed." >&2; exit 1; }

echo "Pods"
echo "----"
kubectl -n release-lab get pods -o wide
echo

echo "Services"
echo "--------"
kubectl -n release-lab get services -o wide
echo

echo "Ingress"
echo "-------"
kubectl -n release-lab get ingress -o wide
echo

echo "Stable service endpoints"
echo "------------------------"
kubectl -n release-lab get endpoints release-stable -o wide
echo

echo "Recent release-lab events"
echo "-------------------------"
kubectl -n release-lab get events --sort-by=.lastTimestamp | tail -n 20
echo

echo "Describe stable ingress"
echo "-----------------------"
kubectl -n release-lab describe ingress release-stable
echo

echo "ingress-nginx controller logs, last 80 lines"
echo "--------------------------------------------"
kubectl -n ingress-nginx logs \
  -l app.kubernetes.io/component=controller \
  --tail=80
