# Wisecow on Kubernetes (Accuknox DevOps Assessment)

Containerised [Wisecow](https://github.com/nyrahul/wisecow) deployed to Kubernetes with TLS and a GitHub Actions CI/CD pipeline.

## Layout
| Path | Purpose |
|---|---|
| `wisecow.sh` | Application source (from upstream) |
| `Dockerfile` | Container image (Ubuntu 22.04, non-root) |
| `k8s/` | Deployment, Service, Ingress (TLS) |
| `scripts/create-tls-secret.sh` | Creates self-signed TLS secret |
| `.github/workflows/ci-cd.yaml` | Build, push to GHCR, deploy |
| `problem2/` | Problem 2 scripts (system health + app health checker) |

## Run locally
```bash
docker build -t wisecow:local .
docker run --rm -p 4499:4499 wisecow:local
curl localhost:4499
```

## Deploy (kind/minikube)
```bash
# 1. Ingress controller
minikube addons enable ingress            # (kind: install ingress-nginx)

# 2. Set your GitHub username in k8s/deployment.yaml, make the GHCR package public

# 3. TLS secret + manifests
./scripts/create-tls-secret.sh wisecow.local
kubectl apply -f k8s/
kubectl get pods,svc,ingress

# 4. Hostname -> ingress IP
echo "$(minikube ip) wisecow.local" | sudo tee -a /etc/hosts
curl -k https://wisecow.local
```

## CI/CD
On every push to `main`:
1. **build-and-push**: builds the image and pushes `ghcr.io/<owner>/wisecow:{latest,<sha>}`.
2. **deploy**: applies `k8s/` and rolls the deployment to the new SHA tag.

The deploy job runs on a self-hosted runner on the same machine as the minikube cluster, so no kubeconfig secret is needed.
Start the runner with `./run.cmd` in the `actions-runner` folder.

## TLS
TLS terminates at the nginx Ingress using the `wisecow-tls` secret (HTTP is redirected to HTTPS).
For automatic certificates use cert-manager with a ClusterIssuer instead of the self-signed script.
