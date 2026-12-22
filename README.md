# TF-EKS — GitOps, Argo CD, Terraform (AWS EKS + Ingress) & GitHub Actions

ריפוזיטורי ההדגמה המלא עבור **מפגש 8 (המפגש המסכם)** — בנוי מ־3 שלבים פשוטים ומדורגים:

1. **שלב 1 — GitOps & Argo CD על Minikube (`argocd/application-minikube.yaml`)**: פריסת המשחק `2048`, החלפה חיה ל־`Tetris` מתוך Git, ו־`Self-Heal` מול שינוי ידני.
2. **שלב 2 — Terraform → AWS EKS + `ingress-nginx` + Argo CD (`terraform/`)**: הקמת `VPC` + קלאסטר `Amazon EKS` + התקנת `ingress-nginx` ו־`Argo CD` אוטומטית דרך `helm_release`, וחשיפת המשחק דרך **`Ingress`**.
3. **שלב 3 (בונוס) — GitHub Actions CI + CD (`.github/workflows/ci-cd.yml`)**: בניית Docker Image מותאם מ־`app/` (`CI`), דחיפה ל־`ghcr.io`, ועדכון אוטומטי של `gitops/game-app/deployment.yaml` (`CD`) כך ש־Argo CD יפרוס לבד.

---

## מבנה הריפו

```text
TF-EKS/
├── gitops/game-app/              # המניפסטים ש-Argo CD מסנכרן מהגיט
│   ├── namespace.yaml
│   ├── deployment.yaml           # משחק 2048 (ברירת מחדל) / החלפה ל-Tetris
│   ├── service.yaml              # ClusterIP :80
│   └── ingress.yaml              # ingressClassName: nginx
├── argocd/
│   ├── application-minikube.yaml # אובייקט Application ל-Minikube
│   └── application-eks.yaml      # אובייקט Application ל-AWS EKS
├── terraform/                    # הקמת VPC + AWS EKS + ingress-nginx + Argo CD
│   ├── providers.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── addons.tf
│   └── outputs.tf
├── app/                          # תמונת משחק מותאמת לשלב הבונוס (CI/CD)
│   ├── Dockerfile
│   └── version.txt
└── .github/workflows/
    ├── ci-cd.yml                 # CI (build/test/push) + CD (עדכון תגית ב-Git)
    └── terraform-check.yml       # fmt/validate + plan אופציונלי עם AWS Secrets
```

---

## שלב 1 — הדגמה מהירה ב־Minikube + Argo CD

```bash
minikube start --driver=docker --cpus=2 --memory=3072
minikube addons enable ingress

kubectl create namespace argocd
kubectl apply --server-side -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl patch configmap argocd-cmd-params-cm -n argocd --type merge -p '{"data":{"server.insecure":"true"}}'
kubectl rollout restart deployment/argocd-server -n argocd
kubectl rollout status deployment/argocd-server -n argocd --timeout=180s

# שליפת סיסמת admin הראשונית ופתיחת UI
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d; echo
kubectl port-forward svc/argocd-server -n argocd 8080:80
```

חיבור האפליקציה לריפו:
```bash
kubectl apply -f argocd/application-minikube.yaml
kubectl port-forward svc/game-app-svc -n game-app 8081:80
# דפדפן: http://localhost:8081
```

החלפה חיה ל־**Tetris** מתוך Git:
עורכים ב־`gitops/game-app/deployment.yaml` את `replicas: 4` ואת `image: bsord/tetris:latest`, ומריצים `git commit && git push`.

---

## שלב 2 — הקמת AWS EKS + `ingress-nginx` + Argo CD עם Terraform

> בסיום ההדגמה חובה להריץ `terraform destroy` כדי לא להשאיר משאבים מחויבים בחשבון AWS!

```bash
cd terraform
terraform init
terraform validate
terraform apply -auto-approve

# חיבור kubectl ושליפת כתובת ה-Ingress הציבורית
aws eks update-kubeconfig --region eu-central-1 --name course-eks-gitops
kubectl get nodes
kubectl get svc ingress-nginx-controller -n ingress-nginx

# פריסת משחק 2048 דרך Argo CD על EKS
kubectl apply -f ../argocd/application-eks.yaml
kubectl get ingress -n game-app
```

ניקוי מלא של הענן בסיום:
```bash
kubectl delete -f ../argocd/application-eks.yaml --ignore-not-found
kubectl delete namespace game-app --ignore-not-found
cd terraform && terraform destroy -auto-approve
```

---

## שלב 3 (בונוס) — הגדרת AWS Secrets ב־GitHub Actions

כדי ש־GitHub Actions יוכל להריץ פקודות מול חשבון AWS (למשל `terraform plan` אוטומטי בקובץ `.github/workflows/terraform-check.yml`), מגדירים Secrets ברמת הריפו:

1. ב־GitHub פותחים את הריפו ← **Settings** ← **Secrets and variables** ← **Actions**.
2. לוחצים על **New repository secret** ומוסיפים את שלושת המשתנים הבאים:

| שם ה־Secret | מה מזינים? | דוגמה |
| --- | --- | --- |
| `AWS_ACCESS_KEY_ID` | ה־Access Key ID של משתמש IAM ייעודי ל־CI/CD | `AKIA...` |
| `AWS_SECRET_ACCESS_KEY` | ה־Secret Access Key התואם | `wJalrXUtn...` |
| `AWS_REGION` | אזור ה־AWS של הקלאסטר | `eu-central-1` |

### המלצת אבטחה חשובה
- **לא** משתמשים במפתחות של חשבון `root` ב־GitHub Secrets — יוצרים משתמש IAM ייעודי עם הרשאות מתאימות ומוחקים/מסובבים את המפתח בסיום הקורס.
- **לא** מוסיפים קובצי `.tfvars`, `terraform.tfstate` או מפתחות גלויים ל־Git (מוגן באמצעות `.gitignore`).
- פייפליין ה־**`ci-cd.yml`** (בניית Docker Image ודחיפה ל־`ghcr.io` + עדכון תגית ל־Argo CD) **אינו צריך AWS Secrets כלל** — הוא משתמש אוטומטית ב־`GITHUB_TOKEN` המובנה של GitHub Actions!

---

## טריגרים (Triggers) ב־GitHub Actions — מה מוגדר ואיך מגדירים?

כן! בשני קובצי ה־Workflow תחת `.github/workflows/` מוגדרים טריגרים אוטומטיים וידניים תחת הסעיף `on:`:

| Workflow | טריגר אוטומטי (`push`) | מסנן נתיבים (`paths`) | טריגר ידני |
| --- | --- | --- | --- |
| `ci-cd.yml` | כל `push` לענף `main` | `app/**` בלבד | `workflow_dispatch` |
| `terraform-check.yml` | כל `push` לענף `main` | `terraform/**` בלבד | `workflow_dispatch` |

- **מניעת לולאה אינסופית ב־`ci-cd.yml`:** גם מסנן `paths: ["app/**"]` (שינוי של `gitops/game-app/deployment.yaml` לא מפעיל שוב את `ci-cd.yml`) וגם התגית **`[skip ci]`** בהודעת ה־Commit של הבוט (`cd-gitops-update`).
- **הפעלה ידנית מממשק GitHub:** נכנסים לריפו ← לשונית **Actions** ← בוחרים Workflow בצד שמאל ← לוחצים **Run workflow** ← **Run workflow**.
- **הפעלה ידנית מהטרמינל (`gh` CLI):**
  ```bash
  gh workflow run ci-cd.yml --repo yp3yp3/TF-EKS --ref main
  gh workflow run terraform-check.yml --repo yp3yp3/TF-EKS --ref main
  ```
- **דוגמאות לטריגרים נוספים נפוצים:**
  ```yaml
  on:
    pull_request:          # רץ אוטומטית בכל Pull Request שנפתח ל-main
      branches: [ main ]
    schedule:              # ריצה מתוזמנת (UTC) — לדוגמה כל יום ב-06:00
      - cron: "0 6 * * *"
    workflow_dispatch:     # הפעלה ידנית עם פרמטרים לבחירת המשתמש
      inputs:
        environment:
          description: "Target environment"
          required: true
          default: "staging"
  ```

