# Kubernetes NGINX Zero-Downtime Release Lab

Blue/green and canary deployment simulation using NGINX Ingress.

## Overview

This project builds a local Kubernetes release lab with `kind` and the
community `ingress-nginx` controller. It simulates a production release where a
company safely moves traffic from version `v1` to version `v2` with canary
routing, promotion, and rollback.

The lab uses one local hostname:

- `release.local`

You do not need to edit `/etc/hosts`. All test commands use `curl --resolve` to
map `release.local` to `127.0.0.1`.

## What You Will Learn

- How to run a local Kubernetes ingress lab with `kind`
- How a stable Ingress routes production traffic
- How blue/green deployments separate old and new app versions
- How ingress-nginx canary annotations shift a percentage of traffic
- How to promote a green release to stable production
- How to roll back traffic to blue
- How to inspect ingress resources, services, endpoints, events, and logs

## Release Story

A fictional company runs a production web application. The current production
version is `blue`, which returns:

```text
Hello from BLUE version v1
```

The team deploys a new release called `green`, which returns:

```text
Hello from GREEN version v2
```

The release flow is:

1. Start with 100% of traffic on blue/v1.
2. Deploy green/v2 without public traffic.
3. Enable a 10% canary to green/v2.
4. Test traffic distribution with curl.
5. Promote green/v2 to stable.
6. Roll back to blue/v1 if needed.

## Architecture

```text
                         curl --resolve
                    release.local:80:127.0.0.1
                                |
                                v
                       host port 127.0.0.1:80
                                |
                                v
                    kind control-plane port map
                                |
                                v
                     ingress-nginx controller
                                |
                  +-------------+-------------+
                  |                           |
                  v                           v
          stable ingress              canary ingress
          release.local               release.local
          90-100% traffic             10% traffic when enabled
                  |                           |
                  v                           v
          release-stable svc          release-green svc
          selector switches           green/v2 pods
          blue <-> green
                  |
          +-------+-------+
          |               |
          v               v
      blue/v1 pods    green/v2 pods
```

## Components

- `kind` local Kubernetes cluster
- Community `ingress-nginx` controller
- Kubernetes `Deployment` resources for blue/v1 and green/v2
- Kubernetes `Service` resources for blue, green, and stable production traffic
- Kubernetes `Ingress` resources for stable and canary routing
- Shell scripts for setup, testing, promotion, rollback, troubleshooting, and cleanup
- Demo containers using `hashicorp/http-echo`

## Prerequisites

Install these tools in WSL2 or Linux:

- Docker Desktop with WSL2 integration, or Docker Engine on Linux
- `kind`
- `kubectl`
- `curl`
- `ss` from `iproute2`

Port `80` must be free on the host because the kind cluster publishes
ingress-nginx on localhost port 80. Port `443` is also mapped for optional
experiments, although the main lab uses HTTP to stay focused on release traffic.

## Folder Structure

```text
k8s-nginx-zero-downtime-release-lab/
  README.md
  LICENSE
  .gitignore
  kind/
    kind-config.yaml
  manifests/
    namespace.yaml
    apps/
      blue-app.yaml
      green-app.yaml
    services/
      blue-service.yaml
      green-service.yaml
      stable-service.yaml
    ingress/
      stable-ingress.yaml
      canary-ingress.yaml
  scripts/
    01-create-cluster.sh
    02-install-nginx-ingress.sh
    03-deploy-blue.sh
    04-deploy-green.sh
    05-enable-canary-10.sh
    06-test-traffic-split.sh
    07-promote-green.sh
    08-rollback-blue.sh
    09-show-troubleshooting-info.sh
    99-cleanup.sh
  docs/
    release-flow.md
    troubleshooting.md
    commands-cheatsheet.md
```

## Step-by-Step Setup

Run all commands from the project root:

```bash
cd k8s-nginx-zero-downtime-release-lab
```

Create the kind cluster:

```bash
bash scripts/01-create-cluster.sh
```

Install the community NGINX Ingress controller:

```bash
bash scripts/02-install-nginx-ingress.sh
```

Deploy blue/v1 as the initial stable production release:

```bash
bash scripts/03-deploy-blue.sh
```

Expected response:

```text
Hello from BLUE version v1
```

## Testing Blue Version

Check the stable route directly:

```bash
curl --resolve release.local:80:127.0.0.1 http://release.local/
```

Expected response:

```text
Hello from BLUE version v1
```

At this point, `release.local` sends 100% of traffic to blue/v1.

## Deploying Green Version

Deploy green/v2:

```bash
bash scripts/04-deploy-green.sh
```

Green is now running inside the cluster, but public traffic still goes to blue.
This is the blue/green safety boundary: deploy first, route later.

## Enabling 10% Canary Traffic

Enable the canary Ingress:

```bash
bash scripts/05-enable-canary-10.sh
```

The canary Ingress uses these ingress-nginx annotations:

```yaml
nginx.ingress.kubernetes.io/canary: "true"
nginx.ingress.kubernetes.io/canary-weight: "10"
```

Most traffic should still go to blue/v1. About 10% should go to green/v2.
Because this is a probabilistic split, small request counts may not show exactly
10%.

## Testing Traffic Distribution

Run the curl loop:

```bash
bash scripts/06-test-traffic-split.sh
```

Use more requests for a smoother estimate:

```bash
REQUESTS=500 bash scripts/06-test-traffic-split.sh
```

Example summary:

```text
Traffic summary
---------------
Total requests: 100
Blue/v1:        91
Green/v2:       9
Other/errors:   0
Green percent:  9%
```

## Promoting Green to Production

Promote green/v2 to stable production:

```bash
bash scripts/07-promote-green.sh
```

This script:

- Patches the `release-stable` Service selector to `track: green`
- Deletes the canary Ingress
- Confirms `release.local` now returns green/v2

Expected response:

```text
Hello from GREEN version v2
```

After promotion, 100% of traffic goes to green/v2.

## Rolling Back to Blue

Roll production traffic back to blue/v1:

```bash
bash scripts/08-rollback-blue.sh
```

This script:

- Patches the `release-stable` Service selector back to `track: blue`
- Deletes the canary Ingress if it exists
- Confirms `release.local` returns blue/v1

Expected response:

```text
Hello from BLUE version v1
```

## Troubleshooting

Show the most useful troubleshooting output:

```bash
bash scripts/09-show-troubleshooting-info.sh
```

Manual commands:

```bash
kubectl -n release-lab get pods -o wide
kubectl -n release-lab get services -o wide
kubectl -n release-lab get ingress -o wide
kubectl -n release-lab get endpoints release-stable -o wide
kubectl -n release-lab describe ingress release-stable
kubectl -n ingress-nginx logs -l app.kubernetes.io/component=controller --tail=80
```

Test the route:

```bash
curl -v --resolve release.local:80:127.0.0.1 http://release.local/
```

## Cleanup

Delete the kind cluster:

```bash
bash scripts/99-cleanup.sh
```

## Portfolio Explanation

In an interview, you can explain this project like this:

```text
I built a local Kubernetes release lab with kind and ingress-nginx that
demonstrates zero-downtime release patterns. The app has blue and green versions,
with production traffic exposed through a stable Ingress. I used ingress-nginx
canary annotations to route 10% of traffic to the green release, validated the
split with curl loops, then promoted green by switching the stable Service
selector. I also included rollback and troubleshooting scripts so the release
flow is repeatable and observable.
```

The important DevOps ideas are controlled traffic shifting, fast rollback,
simple observability, and release automation that works the same way every time.
