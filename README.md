# miniweb

A tiny static website (a single HTML page served by **nginx**), packaged as a container
image and deployable to Kubernetes. Built for the **k8lab** cluster — it deploys behind
Traefik at `http://app.k8s.lab`, joins the Istio mesh, and shows which pod/node served the
request so you can watch load-balancing.

Deployed **manually with Helm** (no GitOps). Vulnerability scanning (Trivy) can hook into
this repo later. See the k8lab **[TESTING procedure](../k8lab/docs/TESTING.md)**
for the full end-to-end validation.

## Layout

```
miniweb/
├── src/index.html                     # the page (pod/node placeholders)
├── docker-entrypoint.d/40-render-podinfo.sh   # fills placeholders from the downward API
├── Dockerfile                         # nginx:1.27-alpine + the page
├── chart/                             # Helm chart (deployed by ArgoCD later)
│   ├── Chart.yaml
│   ├── values.yaml                    # replicas, image, ingress host, resources
│   └── templates/                     # namespace (istio-injection), deployment, service, ingress
└── .github/workflows/build.yml        # build + push image to GHCR
```

Packaged as a **Helm chart** (same tool we use to install Istio), so config is values-driven
and an ArgoCD `Application` can consume it directly.

## Image

Published to **GitHub Container Registry**: `ghcr.io/msrogoncikmail/miniweb`.

- Pushing to `main` (or running the `build` workflow) builds and pushes `:latest` + `:<sha>`.
- **One-time:** make the GHCR package **public** (repo → Packages → miniweb → Package
  settings → Change visibility → Public) so the cluster can pull it without a pull secret.

Build locally instead:
```bash
docker build -t ghcr.io/msrogoncikmail/miniweb:latest .
docker push ghcr.io/msrogoncikmail/miniweb:latest
```

## Deploy (manual Helm)

From the k8lab control node (kubeconfig at `~/.kube/config`, `helm` already installed):
```bash
# namespace is managed outside the chart (so we can mesh-label it)
kubectl create namespace miniweb --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace miniweb istio-injection=enabled --overwrite

helm upgrade --install miniweb ./chart -n miniweb
kubectl -n miniweb rollout status deploy/miniweb
kubectl -n miniweb get pods -o wide          # 2/2 per pod (nginx + istio-proxy), spread across nodes
```

Override any value, e.g. a different host or tag:
```bash
helm upgrade --install miniweb ./chart -n miniweb --create-namespace \
  --set ingress.host=app.k8s.lab --set image.tag=latest
```

Lint / preview the rendered manifests:
```bash
helm lint ./chart
helm template miniweb ./chart | less
```

## Reach it

- **In the lab:** `app.k8s.lab` resolves (via the DNS VM) to the Traefik node IP —
  `curl -H 'Host: app.k8s.lab' http://10.20.0.10` or `curl http://app.k8s.lab` from a host
  using the lab DNS.
- **From your laptop:** set up in the exposure step (host DNAT `public IP → Traefik` +
  `/etc/hosts` `92.240.236.108 app.k8s.lab`), then browse `http://app.k8s.lab`.

## Optional next

- **Scans:** a Trivy step in `build.yml` (image CVEs) plus Trivy config/misconfig scanning of
  the rendered chart (`helm template ./chart | trivy config -`).
