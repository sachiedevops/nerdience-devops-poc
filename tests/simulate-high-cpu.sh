#!/usr/bin/env bash
set -euo pipefail

echo "Deploying CPU stress pod..."
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: cpu-stress-test
  namespace: default
  labels:
    app: cpu-stress-test
spec:
  containers:
    - name: stress
      image: busybox:1.36
      command: ["sh", "-c", "while true; do :; done"]
      resources:
        requests:
          cpu: 100m
          memory: 32Mi
        limits:
          cpu: 500m
          memory: 64Mi
YAML

echo "CPU stress running. Wait ~2 minutes and check Grafana -> Alerting -> Alert rules for HighCPUUsage!"
echo "To stop it later, run: kubectl delete pod cpu-stress-test"
