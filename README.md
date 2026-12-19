# Nerdience DevOps PoC

Production-style local DevOps Proof of Concept running a containerized Flask microservice on **k3s**, deployed with **Helm**, automated via **GitHub Actions** (self-hosted runner), and observed with **Prometheus, Grafana, Alertmanager, and Loki/Promtail**.

## Architecture & Stack
- **Containerization:** Docker + Gunicorn (`seachieee/nerdience-flask-app`)
- **Orchestration:** Local k3s (Kubernetes) on Ubuntu / WSL 2 with Traefik Ingress (`Host: flask.local`)
- **Packaging:** Custom Helm chart (`charts/flask-app`) with ConfigMap, Secret, Deployment, Service, Ingress, and health probes
- **CI/CD:** GitHub Actions (`.github/workflows/ci-cd.yml`)
  - `build-and-push`: Runs on `ubuntu-latest`, pushes short-SHA and `latest` tags to Docker Hub
  - `deploy`: Runs on a local `self-hosted` runner, deploys via `helm upgrade --install`
- **Observability (`monitoring` namespace):**
  - `kube-prometheus-stack` (Prometheus, Grafana, Alertmanager, kube-state-metrics)
  - `loki-stack` (Loki + Promtail log aggregation)
  - Custom alert rules (`monitoring/prometheus/alert-rules.yaml`): `PodCrashLooping`, `PodNotReady`, `HighCPUUsage`

## Repository Structure
- `app/` — Flask + Gunicorn microservice and Dockerfile
- `charts/flask-app/` — Helm chart templates and `values.yaml`
- `.github/workflows/ci-cd.yml` — CI/CD pipeline
- `monitoring/` — Helm values for Prometheus/Grafana/Loki and `PrometheusRule` alerts
- `tests/` — Failure simulation scripts (`simulate-crashloop.sh`, `simulate-high-cpu.sh`)
- `docs/RCA.md` — Root Cause Analysis for both simulated incidents

## Quick Verification

    kubectl get pods
    kubectl get pods -n monitoring

    curl -H "Host: flask.local" [http://127.0.0.1/](http://127.0.0.1/)
    curl -H "Host: flask.local" [http://127.0.0.1/health](http://127.0.0.1/health)

    # Access Grafana (admin / admin)
    kubectl port-forward -n monitoring svc/kube-prometheus-stack-grafana --address 0.0.0.0 3000:80

## Failure Simulations & RCA

    ./tests/simulate-crashloop.sh
    ./tests/simulate-high-cpu.sh

See [`docs/RCA.md`](docs/RCA.md) for detection, root cause, and remediation notes.

## Known Environment Notes
- On **WSL 2**, `prometheus-node-exporter` may show `CreateContainerError` due to host mount restrictions. This does not affect pod metrics, custom `flask-app.rules` alerts, Grafana dashboards, or Loki log collection.
