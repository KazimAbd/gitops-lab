#!/usr/bin/env bash
# M5: kubectl argo rollouts plagini (bir defe qurulur) + Rollouts dashboard port-forward (3100)
set -e
if ! command -v kubectl-argo-rollouts >/dev/null; then
  curl -sLo /tmp/kar https://github.com/argoproj/argo-rollouts/releases/latest/download/kubectl-argo-rollouts-linux-amd64
  sudo install /tmp/kar /usr/local/bin/kubectl-argo-rollouts
fi
kubectl -n argo-rollouts rollout status deploy/argo-rollouts --timeout=300s
(while true; do kubectl -n argo-rollouts port-forward svc/argo-rollouts-dashboard 3100:3100 >/dev/null 2>&1; sleep 2; done) &
echo "Hazir. Izle: kubectl argo rollouts get rollout podinfo -n canary --watch"
echo "Dashboard: PORTS tabinda 3100"
