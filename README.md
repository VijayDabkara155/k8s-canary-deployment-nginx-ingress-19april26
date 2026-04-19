# 🚀 Kubernetes Canary Deployment with NGINX Ingress

## 📌 Overview
This project demonstrates **Canary Deployment** using Kubernetes and NGINX Ingress.

- Stable → NGINX
- Canary → Apache
- Traffic split using Ingress annotations

## 🏗️ Architecture
Client → Ingress → Service → Pods

## ⚙️ Files
- stable.yaml → stable deployment
- canary.yaml → canary deployment
- service-stable.yaml
- service-canary.yaml
- ingress-stable.yaml
- ingress-canary.yaml

## 🚀 Run

```bash
kubectl apply -f .
