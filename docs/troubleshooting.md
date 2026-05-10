# Troubleshooting

## Run the Troubleshooting Script

```bash
bash scripts/09-show-troubleshooting-info.sh
```

This prints pods, services, ingress resources, endpoints, recent events,
Ingress details, and ingress-nginx logs.

## release.local Does Not Respond

Confirm the cluster exists:

```bash
kind get clusters
```

Confirm ingress-nginx is ready:

```bash
kubectl -n ingress-nginx get pods
kubectl -n ingress-nginx wait --for=condition=Ready pod -l app.kubernetes.io/component=controller --timeout=300s
```

Confirm the app resources exist:

```bash
kubectl -n release-lab get pods,svc,ingress
```

Test with `curl --resolve`:

```bash
curl -v --resolve release.local:80:127.0.0.1 http://release.local/
```

## Canary Does Not Look Like Exactly 10%

The canary split is probabilistic. A small number of requests can produce uneven
results. Run more requests:

```bash
REQUESTS=500 bash scripts/06-test-traffic-split.sh
```

Also confirm the canary Ingress exists:

```bash
kubectl -n release-lab get ingress release-green-canary -o yaml
```

## Stable Traffic Goes to the Wrong Version

Check the stable Service selector:

```bash
kubectl -n release-lab get service release-stable -o yaml
```

Check which pods are behind the stable Service:

```bash
kubectl -n release-lab get endpoints release-stable -o wide
```

Promote green again:

```bash
bash scripts/07-promote-green.sh
```

Rollback to blue:

```bash
bash scripts/08-rollback-blue.sh
```

## Inspect Access Logs

View ingress-nginx controller logs:

```bash
kubectl -n ingress-nginx logs -l app.kubernetes.io/component=controller --tail=100
```

Generate traffic in another terminal:

```bash
REQUESTS=50 bash scripts/06-test-traffic-split.sh
```

Then check the logs again.

## Port 80 Is Already in Use

The kind cluster maps host port `80` to the ingress controller. Stop the service
using the port, or change the mapping in `kind/kind-config.yaml` and update the
curl commands accordingly.

On Linux or WSL2:

```bash
ss -tuln | grep ':80'
```
