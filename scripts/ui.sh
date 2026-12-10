#!/usr/bin/env bash
# Argo CD UI: port-forward kesilende ozu yeniden qosulur (fonda isleyir)
pkill -f "port-forward svc/argocd-server" 2>/dev/null
setsid nohup bash -c 'while true; do kubectl -n argocd port-forward svc/argocd-server 8080:80 >/dev/null 2>&1; sleep 2; done' >/dev/null 2>&1 &
echo "Argo CD UI fonda acildi: PORTS tabinda 8080 -> globus. Dayandirmaq: pkill -f port-forward"