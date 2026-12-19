# Root Cause Analysis (RCA) — Failure Simulations

## Incident 1: PodCrashLooping (`crashloop-test`)
- **Date / Environment:** Dec 19, 2026 — Local k3s cluster (WSL 2, Ubuntu)
- **Trigger Script:** `tests/simulate-crashloop.sh`
- **Symptom / Detection:**
  - Pod entered `CrashLoopBackOff` with 3 restarts within ~60 seconds.
  - Prometheus alert rule `PodCrashLooping` transitioned to **Firing** in Grafana (`flask-app.rules`).
- **Root Cause:**
  - The container intentionally executed a failing command (`exit 1` after printing `Simulating fatal startup error`), simulating a fatal startup configuration or dependency crash.
- **Resolution / Remediation:**
  - Verified failure logs via **Loki** (`{pod="crashloop-test"}`) and `kubectl describe pod`.
  - Removed the faulty test pod (`kubectl delete pod crashloop-test`).
  - **Preventive Action:** Validate required environment variables/secrets via Kubernetes readiness/liveness probes and ConfigMaps/Secrets before promoting new Helm releases in CI/CD.

## Incident 2: HighCPUUsage (`cpu-stress-test`)
- **Date / Environment:** Dec 19, 2026 — Local k3s cluster (WSL 2, Ubuntu)
- **Trigger Script:** `tests/simulate-high-cpu.sh`
- **Symptom / Detection:**
  - Sustained busy-loop (`while true; do :; done`) pushed container CPU usage above the 150m alert threshold.
  - Prometheus alert rule `HighCPUUsage` transitioned to **Firing** in Grafana (`flask-app.rules`).
- **Root Cause:**
  - Unbounded CPU-intensive loop inside the container hitting the configured resource limits (500m CPU).
- **Resolution / Remediation:**
  - Confirmed CPU spike on Grafana's **Kubernetes / Compute Resources / Namespace (Pods)** dashboard.
  - Deleted the stress pod (`kubectl delete pod cpu-stress-test`).
  - **Preventive Action:** Keep CPU requests/limits defined in Helm `values.yaml` to prevent noisy-neighbor impact on other cluster workloads.
