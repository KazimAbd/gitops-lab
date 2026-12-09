# CGOA GitOps Lab

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new/KazimAbd/gitops-lab?quickstart=1)

CGOA imtahanının 5 bölməsini əllə sınamaq üçün laboratoriya. Mühit: GitHub Codespaces (pulsuz, kart istəmir) → içində `kind` Kubernetes klasteri → Argo CD və Flux.

| İmtahan bölməsi | Çəki | Modul |
|---|---|---|
| GitOps Principles | 30% | M1, M2, M3 |
| GitOps Terminology | 20% | M2, M3 |
| GitOps Patterns | 20% | M4, M5 |
| Related Practices | 16% | M6 |
| Tooling | 14% | M4, M7 |

## Başlamaq
```bash
bash scripts/up.sh                       # kind klaster + Argo CD
kubectl apply -f clusters/root-app.yaml  # App of Apps → dev və prod avtomatik qalxır
```

## M1 — Declarative (Prinsip 1)
Hər şey YAML-dır: `apps/podinfo/`. Heç bir `kubectl run`, `kubectl scale` yoxdur.
- Sual: *İmperativ* (`kubectl scale --replicas=3`) ilə *deklarativ* (`replicas: 3` faylda) fərqi nədir?

## M2 — Versioned & Immutable (Prinsip 2)
Git = **state store** (vəziyyət anbarı). Hər dəyişiklik commit-dir.
- `apps/podinfo/overlays/prod` faylında replicas-ı 3 et → commit → Argo CD özü tətbiq edir.
- Geri qaytarmaq = `git revert`. **Rollback Git-dən olur, klasterdən yox.**
- İmic teqi `6.7.0` sabitdir (`latest` yox) → immutable.

## M3 — Pulled automatically & Continuously reconciled (Prinsip 3, 4)
- **Pull:** Argo CD klasterin *içindədir*, Git-i özü oxuyur. CI-ın klasterə tokeni yoxdur (Bopa Bank-dakı push modelindən fərq!).
- **Drift:** `kubectl -n prod scale deploy/podinfo --replicas=5` → bir neçə saniyəyə Argo CD onu 2-yə qaytarır (`selfHeal`). Buna **reconciliation** deyilir.
- `kubectl -n prod delete deploy podinfo` → yenidən yaranır.
- Terminlər: desired state (Git), actual state (klaster), drift, reconciliation loop, feedback.

## M4 — Patterns: App of Apps, mühitlər
- `clusters/root-app.yaml` bir Application-dır, o da `clusters/lab/` içindəki digərlərini idarə edir.
- **Promotion:** dev overlay-də dəyişiklik → yoxla → eyni dəyişikliyi prod overlay-ə PR ilə köçür.
- Kustomize: `kustomize build apps/podinfo/overlays/prod` — base + patch.

## M5 — Patterns: Progressive delivery
- Argo Rollouts ilə canary: 20% → 50% → 100%, problem olsa avtomatik geri.
- Sınaq: imici `6.7.1`-ə dəyiş, trafik paylanmasına bax.

## M6 — Related practices
- **CI vs CD ayrılığı:** CI imic yığır və Git-dəki teqi yeniləyir; CD (Argo CD) yalnız Git-ə baxır.
- **Secrets:** Git-ə sirr açıq yazılmaz → Sealed Secrets ilə şifrəli sirr commit et.
- **Policy as code:** Kyverno qaydası: `latest` teqli imic qadağan.

## M7 — Tooling: Flux ilə müqayisə
- Eyni podinfo-nu Flux ilə qaldır: `GitRepository` + `Kustomization`.
- Argo CD (UI, Application CRD) vs Flux (CLI, toolkit controllers) — ikisi də pull-based.
