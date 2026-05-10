# Commands Cheatsheet

Run commands from the project root.

## Full Demo

```bash
bash scripts/01-create-cluster.sh
bash scripts/02-install-nginx-ingress.sh
bash scripts/03-deploy-blue.sh
bash scripts/04-deploy-green.sh
bash scripts/05-enable-canary-10.sh
bash scripts/06-test-traffic-split.sh
bash scripts/07-promote-green.sh
bash scripts/08-rollback-blue.sh
```

## Test the Route

```bash
curl --resolve release.local:80:127.0.0.1 http://release.local/
```

## Test More Canary Requests

```bash
REQUESTS=500 bash scripts/06-test-traffic-split.sh
```

## View Kubernetes Objects

```bash
kubectl -n release-lab get all
kubectl -n release-lab get ingress
kubectl -n release-lab get endpoints release-stable -o wide
```

## Describe Ingress

```bash
kubectl -n release-lab describe ingress release-stable
kubectl -n release-lab describe ingress release-green-canary
```

## View ingress-nginx Logs

```bash
kubectl -n ingress-nginx logs -l app.kubernetes.io/component=controller --tail=100
```

## Promote and Roll Back

```bash
bash scripts/07-promote-green.sh
bash scripts/08-rollback-blue.sh
```

## Manual Selector Patch

Promote green:

```bash
kubectl -n release-lab patch service release-stable --type merge -p '{"spec":{"selector":{"app":"release-demo","track":"green"}}}'
```

Rollback blue:

```bash
kubectl -n release-lab patch service release-stable --type merge -p '{"spec":{"selector":{"app":"release-demo","track":"blue"}}}'
```

## Cleanup

```bash
bash scripts/99-cleanup.sh
```
