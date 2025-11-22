#!/bin/bash

set -e

echo "=================================================="
echo "🚀 Starting Wikipedia K8s Assignment"
echo "=================================================="

# Start Docker daemon in background with cgroup fix
echo "📦 Starting Docker daemon..."
dockerd --host=unix:///var/run/docker.sock \
  --storage-driver=overlay2 \
  --exec-opt native.cgroupdriver=cgroupfs \
  2>&1 | grep -v "cgroup" &

# Wait for Docker to be ready
echo "⏳ Waiting for Docker daemon..."
timeout=60
while ! docker info >/dev/null 2>&1; do
    timeout=$((timeout - 1))
    if [ $timeout -le 0 ]; then
        echo "❌ Docker daemon failed to start"
        exit 1
    fi
    sleep 1
done
echo "✅ Docker daemon is ready"

# Build FastAPI Docker image
echo ""
echo "🔨 Building FastAPI Docker image..."
cd /workspace/wiki-service
docker build -t fastapi-wiki:latest .
echo "✅ FastAPI image built successfully"

# Create KIND cluster with port mapping
echo ""
echo "🎯 Creating KIND cluster (this may take 2-3 minutes)..."
kind create cluster --name wiki-cluster --config /workspace/kind-config.yaml --wait 3m

if [ $? -ne 0 ]; then
    echo "❌ KIND cluster creation failed"
    exit 1
fi

echo "✅ KIND cluster created successfully"

# Update kubeconfig
export KUBECONFIG="$(kind get kubeconfig-path --name wiki-cluster 2>/dev/null || echo ~/.kube/config)"
kubectl cluster-info --context kind-wiki-cluster

echo "📝 Kubeconfig updated"
echo "⏳ Waiting for cluster to be fully ready..."
sleep 10

# Load FastAPI image into KIND cluster
echo ""
echo "📥 Loading FastAPI image into KIND cluster..."
kind load docker-image fastapi-wiki:latest --name wiki-cluster
echo "✅ Image loaded successfully"

# Wait for cluster to be fully ready
echo ""
echo "⏳ Waiting for cluster to be ready..."
sleep 10
kubectl wait --for=condition=ready node --all --timeout=120s

# Install NGINX Ingress Controller
echo ""
echo "🌐 Installing NGINX Ingress Controller..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml

# Wait for ingress controller to be ready
echo "⏳ Waiting for Ingress Controller..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=180s

echo "✅ Ingress Controller is ready"

# Install Helm chart
echo ""
echo "📊 Deploying application with Helm..."
cd /workspace
helm install wiki-app ./wiki-chart --wait --timeout=5m

echo ""
echo "⏳ Waiting for all pods to be ready..."
kubectl wait --for=condition=ready pod --all --timeout=300s

echo ""
echo "=================================================="
echo "✅ Deployment Complete!"
echo "=================================================="
echo ""
echo "📍 Endpoints:"
echo "   - FastAPI (Users):   http://localhost:8080/users"
echo "   - FastAPI (Posts):   http://localhost:8080/posts"
echo "   - Prometheus:        http://localhost:8080/metrics"
echo "   - Grafana Dashboard: http://localhost:8080/grafana/d/creation-dashboard-678/creation"
echo ""
echo "📊 Grafana Credentials:"
echo "   - Username: admin"
echo "   - Password: admin"
echo ""
echo "🔍 Useful Commands:"
echo "   - Check pods:        kubectl get pods"
echo "   - Check services:    kubectl get svc"
echo "   - View logs:         kubectl logs -l app=fastapi"
echo "   - Port forward:      kubectl port-forward svc/grafana 3000:3000"
echo ""
echo "=================================================="

# Keep container running
tail -f /dev/null

