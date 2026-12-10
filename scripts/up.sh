#!/usr/bin/env bash
# kind klasteri + Argo CD
set -e
# Codespace yeniden acilanda dayanmis klaster konteynerini oyat
if kind get clusters 2>/dev/null | grep -q gitops; then docker start gitops-control-plane >/dev/null; kubectl wait --for=condition=Ready node --all --timeout=180s; else kind create cluster --name gitops --wait 120s; fi
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
# Codespaces port forward ucun: HTTPS yonlendirmesini sondur
kubectl -n argocd patch configmap argocd-cmd-params-cm --type merge -p '{"data":{"server.insecure":"true"}}'
kubectl -n argocd rollout restart deploy/argocd-server
kubectl -n argocd rollout status deploy/argocd-server --timeout=300s
echo "Argo CD admin parolu:"; kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
echo "UI: kubectl -n argocd port-forward svc/argocd-server 8080:80  -> PORTS tabinda 8080 globus"
kubectl apply -f clusters/root-app.yaml
