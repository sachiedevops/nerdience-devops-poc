#!/usr/bin/env bash
set -euo pipefail

echo "Deploying crashlooping test pod..."
kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: crashloop-test
  namespace: default
  labels:
    app: crashloop-test
spec:
  restartPolicy: Always
  containers:
    - name: crasher
      image: busybox:1.36
      command: ["sh", "-c", "echo 'Simulating fatal startup error at $(date)'; sleep 3; exit 1"]
YAML

echo "Waiting 75s for restarts and alert evaluation..."
kubectl get pod crashloop-test -w &
WPID=$!
sleep 75
kill $WPID 2>/dev/null || true
kubectl get pod crashloop-test
echo "Check Grafana -> Alerting -> Alert rules for PodCrashLooping / PodNotReady!"
echo "Check Grafana -> Explore -> Loki with query: {pod=\"crashloop-test\"}"
