# TF-EKS — GitOps, Argo CD, Terraform (AWS EKS) & GitHub Actions

ריפוזיטורי הדגמה עבור המפגש המסכם של הקורס (שיעור 8):

1. **שלב 1 — GitOps & Argo CD על Minikube:** פריסת משחק `2048` ← החלפה חיה ל־`Tetris` מתוך Git + Self-Heal.
2. **שלב 2 — Terraform → AWS EKS + Ingress + Argo CD:** הקמת קלאסטר Amazon EKS, התקנת `ingress-nginx` ו־Argo CD אוטומטית באמצעות `helm_release`, וחשיפת המשחק דרך `Ingress`.
3. **שלב 3 (בונוס) — GitHub Actions CI + CD:** בניית Docker Image אוטומטית (`CI`) ועדכון תגית הגרסה בריפו כך ש־Argo CD יפרוס לבד (`CD`).

> הגדרת Secrets ב־GitHub Actions (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_REGION`) תתווסף במלואה במדריך של הריפו.
