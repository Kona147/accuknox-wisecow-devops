# accuknox-wisecow-devops

Containerized deployment of the **Wisecow** application with Kubernetes manifests, automated CI/CD via GitHub Actions, and operational Bash scripts.

## Repository Visibility

This repository is set to **Public** (resolving the assessment prompt's private vs. public note) so reviewers can access all artifacts.

## Project Structure

- `.github/workflows/ci-cd.yaml` — GitHub Actions pipeline (`Build, Push & Deploy Wisecow`)
- `Dockerfile` — Container build definition for Wisecow
- `wisecow.sh` — Application entrypoint script
- `k8s/` — Kubernetes manifests:
  - `deployment.yaml`
  - `service.yaml`
  - `ingress.yaml`
- `scripts/` — Automation scripts:
  - `backup.sh`
  - `system_health.sh`

## CI/CD Pipeline

The workflow in `.github/workflows/ci-cd.yaml` runs on every push to `main`:

1. **build-and-push** — Builds the Docker image and pushes both `latest` and commit SHA tags to Docker Hub (`isr143/wisecow`).
2. **deploy** — Applies the Kubernetes manifests in `k8s/` and rolls out the updated image when `KUBE_CONFIG` is configured; otherwise, deployment steps are skipped cleanly.

### Required GitHub Secrets

| Secret Name | Purpose |
| --- | --- |
| `DOCKERHUB_USERNAME` | Docker Hub username (`isr143`) |
| `DOCKERHUB_TOKEN` | Docker Hub Personal Access Token |
| `KUBE_CONFIG` | Base64-encoded kubeconfig (optional; enables automated deploy) |

## Docker Image

- Repository: `isr143/wisecow`
- Tags: `latest` and `<github.sha>`

## Kubernetes Deployment

Apply the manifests manually with:

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/ingress.yaml
kubectl rollout status deployment/wisecow-deployment
