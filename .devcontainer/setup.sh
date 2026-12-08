#!/usr/bin/env bash
# Alətlər: kind (lokal Kubernetes), argocd CLI, flux CLI, kustomize
set -e
curl -sLo /tmp/kind https://kind.sigs.k8s.io/dl/v0.24.0/kind-linux-amd64 && sudo install /tmp/kind /usr/local/bin/kind
curl -sLo /tmp/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64 && sudo install /tmp/argocd /usr/local/bin/argocd
curl -s https://fluxcd.io/install.sh | sudo bash
curl -s "https://raw.githubusercontent.com/kubernetes-sigs/kustomize/master/hack/install_kustomize.sh" | bash && sudo mv kustomize /usr/local/bin/
echo "Alətlər hazırdır. Klaster üçün: bash scripts/up.sh"
