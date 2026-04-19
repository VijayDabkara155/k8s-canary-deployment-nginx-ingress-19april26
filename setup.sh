#!/bin/bash

set -e

echo "🚀 Starting server setup..."

# -----------------------------
# System update
# -----------------------------
echo "📦 Updating system..."
apt-get update -y && apt-get upgrade -y

# Install essentials
echo "🔧 Installing basic tools..."
apt-get install -y curl wget git unzip apt-transport-https ca-certificates gnupg lsb-release

# -----------------------------
# Install Docker
# -----------------------------
echo "🐳 Installing Docker..."
curl -fsSL https://get.docker.com | sh

systemctl enable docker
systemctl start docker

usermod -aG docker $USER

# -----------------------------
# Install kubectl
# -----------------------------
echo "☸️ Installing kubectl..."
curl -LO "https://dl.k8s.io/release/$(curl -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm kubectl

# -----------------------------
# Install k3d
# -----------------------------
echo "⚙️ Installing k3d..."
curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash

# -----------------------------
# Create k3d cluster WITHOUT Traefik
# -----------------------------
echo "🌐 Creating k3d cluster (no Traefik)..."
k3d cluster create dev \
  --agents 2 \
  -p "80:80@loadbalancer" \
  -p "443:443@loadbalancer" \
  --k3s-arg "--disable=traefik@server:0"

# Set kubeconfig
export KUBECONFIG=$(k3d kubeconfig write dev)

# -----------------------------
# Install NGINX Ingress
# -----------------------------
echo "🌍 Installing NGINX Ingress..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml

echo "⏳ Waiting for ingress controller..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s

# -----------------------------
# Install cert-manager
# -----------------------------
echo "🔐 Installing cert-manager..."
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml

echo "⏳ Waiting for cert-manager..."
kubectl wait --for=condition=Available deployment \
  --all -n cert-manager --timeout=180s

# -----------------------------
# Verify
# -----------------------------
echo "✅ Setup completed!"
echo ""
echo "👉 Verify:"
echo "kubectl get nodes"
echo "kubectl get pods -A"
