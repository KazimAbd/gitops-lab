#!/usr/bin/env bash
# M6: kubeseal CLI (bir dəfə) + controller-lərin hazır olmasını gözlə
set -e
if ! command -v kubeseal >/dev/null; then
  curl -sL https://github.com/bitnami-labs/sealed-secrets/releases/download/v0.41.2/kubeseal-0.41.2-linux-amd64.tar.gz | tar xz -C /tmp kubeseal
  sudo install /tmp/kubeseal /usr/local/bin/kubeseal
fi
kubectl -n kube-system rollout status deploy/sealed-secrets-controller --timeout=300s
kubectl -n kyverno rollout status deploy/kyverno-admission-controller --timeout=300s
kubectl get validatingpolicy
echo "Hazir."
