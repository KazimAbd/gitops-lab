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
**Fikir:** yeni versiyanı birdən hamıya vermə — əvvəl kiçik hissəyə (canary), yaxşıdırsa addım-addım artır, pisdirsə avtomatik geri qayıt. Hər addımda istinad yenə Git-dir.

Fayllar: `clusters/lab/argo-rollouts.yaml` (Rollouts controller-in özü də Helm chart ilə **GitOps-la** qurulur), `apps/podinfo-canary/rollout.yaml` (`Deployment` yerinə `Rollout`, 5 pod, addımlar 20% → pauza → 60% → 30 san → 100%).

**Hazırlıq** (Codespace terminalında):
```bash
git pull
bash scripts/rollouts.sh        # plagin + dashboard (PORTS → 3100)
kubectl argo rollouts get rollout podinfo -n canary --watch   # 2-ci terminalda açıq saxla
```

**Sınaq 1 — uğurlu canary:**
1. `apps/podinfo-canary/rollout.yaml`-da imici `6.7.1`, mesajı `Canary v2` et → commit → push.
2. Argo CD dəyişikliyi Git-dən çəkir → Rollout 1 yeni pod (20%) qaldırır və **pauzada dayanır**.
3. Təsdiq: `kubectl argo rollouts promote podinfo -n canary` → 60% → 30 san → 100%.

**Sınaq 2 — avtomatik geri qayıtma:**
1. İmici mövcud olmayan `9.9.9` et → commit → push.
2. Yeni pod qalxa bilmir (ImagePullBackOff) → 60 san sonra `progressDeadlineAbort` → Rollout **Degraded/Aborted**, köhnə 5 pod trafiki saxlayır, istifadəçi heç nə hiss etmir.
3. Düzgün düzəliş GitOps yolu ilədir: `git revert HEAD` → push. (Klasterdə əl ilə düzəltsən, Git ilə uyğunsuzluq — drift — yaranır.)

**İmtahan terminləri:** progressive delivery, canary, blue-green (alternativ: iki tam mühit, trafik birdən keçir), analysis/metrics-based promotion, abort/rollback, `Rollout` CRD.
- Sual: Canary ilə blue-green arasında fərq nədir? Hansında resurs ikiqat lazımdır?
- Sual: Rollout abort olanda Git-dəki desired state nədir və bu niyə "drift" sayılmır, amma düzəldilməlidir?

## M6 — Related practices
- **CI vs CD ayrılığı:** CI imic yığır və Git-dəki teqi yeniləyir; CD (Argo CD) yalnız Git-ə baxır.
- **Secrets:** Git-ə sirr açıq yazılmaz → Sealed Secrets ilə şifrəli sirr commit et.
- **Policy as code:** Kyverno qaydası: `latest` teqli imic qadağan.

Fayllar: `clusters/lab/sealed-secrets.yaml`, `clusters/lab/kyverno.yaml`, `clusters/lab/policies.yaml`, `policies/disallow-latest-tag.yaml`. Hazırlıq: `git pull && bash scripts/m6.sh`.

**Sınaq A — Sealed Secrets:**
```bash
kubectl create secret generic db-pass -n dev --from-literal=password=Gizli123 --dry-run=client -o yaml \
  | kubeseal -o yaml > apps/podinfo/overlays/dev/db-pass-sealed.yaml
cat apps/podinfo/overlays/dev/db-pass-sealed.yaml      # parol görünmür, yalnız şifrəli mətn
```
`apps/podinfo/overlays/dev/kustomization.yaml` → `resources:` siyahısına `- db-pass-sealed.yaml` əlavə et → commit → push.
Yoxla: `kubectl -n dev get secret db-pass -o jsonpath='{.data.password}' | base64 -d` → `Gizli123`. Açarı yalnız klasterdəki controller bilir.

**Sınaq B — Kyverno (policy as code):**
1. `kubectl -n dev run test --image=nginx:latest` → **rədd edilir** (qayda işləyir).
2. GitOps yolu ilə: dev overlay-də imici `latest` et → push → Argo CD sync **uğursuz olur**, səbəbi Kyverno mesajıdır. `git revert` ilə qaytar.

**İmtahan terminləri:** secrets management (Sealed Secrets, SOPS, External Secrets), policy as code (Kyverno, OPA Gatekeeper), admission controller, CI/CD ayrılığı, DevSecOps.

## M7 — Tooling: Flux ilə müqayisə
- Eyni podinfo-nu Flux ilə qaldır: `GitRepository` + `Kustomization`.
- Argo CD (UI, Application CRD) vs Flux (CLI, toolkit controllers) — ikisi də pull-based.
