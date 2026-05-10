# Release Flow

This lab demonstrates a practical release flow with Kubernetes and
ingress-nginx.

## 1. Blue Is Stable

`release.local` starts on the stable Ingress:

```text
release.local -> release-stable Service -> blue/v1 pods
```

The `release-stable` Service selector is:

```yaml
selector:
  app: release-demo
  track: blue
```

## 2. Green Is Deployed

Green/v2 is deployed with its own Deployment and Service:

```text
release-green Service -> green/v2 pods
```

No public traffic is routed to green yet.

## 3. Canary Is Enabled

The canary Ingress uses the same host as the stable Ingress:

```text
release.local
```

ingress-nginx recognizes the canary annotations and sends a weighted portion of
traffic to green:

```yaml
nginx.ingress.kubernetes.io/canary: "true"
nginx.ingress.kubernetes.io/canary-weight: "10"
```

## 4. Green Is Promoted

Promotion patches the stable Service selector:

```yaml
selector:
  app: release-demo
  track: green
```

Then the canary Ingress is removed because green is no longer a canary. It is
the stable production version.

## 5. Blue Is Available for Rollback

Blue/v1 remains deployed. Rollback simply patches the stable Service selector
back to:

```yaml
selector:
  app: release-demo
  track: blue
```

This keeps the rollback path simple and fast.
