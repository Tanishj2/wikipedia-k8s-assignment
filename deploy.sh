#!/bin/bash

# Helper script to manually deploy or update the application
# Usage: docker exec -it <container_id> /workspace/deploy.sh

set -e

echo "=================================================="
echo "🔄 Deploying/Updating Wiki Application"
echo "=================================================="

# Rebuild FastAPI image if needed
if [ "$1" == "--rebuild" ]; then
    echo "🔨 Rebuilding FastAPI image..."
    cd /workspace/wiki-service
    docker build -t fastapi-wiki:latest .
    kind load docker-image fastapi-wiki:latest --name wiki-cluster
    echo "✅ Image rebuilt and loaded"
fi

# Deploy or upgrade Helm chart
echo "📊 Deploying Helm chart..."
cd /workspace
helm upgrade --install wiki-app ./wiki-chart --wait --timeout=5m

echo ""
echo "⏳ Waiting for pods to be ready..."
kubectl wait --for=condition=ready pod --all --timeout=300s

echo ""
echo "✅ Deployment successful!"
echo ""
echo "📍 Check status:"
echo "   kubectl get pods"
echo "   kubectl get svc"
echo "   kubectl get ingress"
echo ""

