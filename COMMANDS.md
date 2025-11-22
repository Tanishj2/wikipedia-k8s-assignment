# Commands for Screenshots

Run these commands to capture proof of working deployment:

## 1. All Pods Running
```bash
kubectl get pods -o wide
```
Shows all pods with their status, IPs, and nodes.

## 2. All Services
```bash
kubectl get svc
```
Shows FastAPI, PostgreSQL, Prometheus, Grafana services.

## 3. Deployments Status
```bash
kubectl get deployments
```
Shows replica counts and ready status.

## 4. HPA (Auto-scaling)
```bash
kubectl get hpa
```
Shows horizontal pod autoscaler with CPU/Memory targets.

## 5. Persistent Volume Claims
```bash
kubectl get pvc
```
Shows PostgreSQL storage is bound.

## 6. Ingress Configuration
```bash
kubectl get ingress
kubectl describe ingress wiki-ingress
```
Shows routing rules for all services.

## 7. Full Resource Overview
```bash
kubectl get all
```
Shows everything at once - pods, services, deployments, replicasets.

## 8. API Call - Create User
```bash
curl -X POST http://localhost:8080/users \
  -H "Content-Type: application/json" \
  -d '{"name":"TestUser"}' | jq
```

## 9. API Call - Get User
```bash
curl http://localhost:8080/users/1 | jq
```

## 10. Prometheus Metrics
```bash
curl http://localhost:8080/metrics | grep created_total
```
Shows user and post counters.

## 11. Pod Logs (FastAPI)
```bash
kubectl logs -l app=fastapi --tail=20
```
Shows recent API requests.

## 12. Helm Release Status
```bash
helm list
helm status wiki-app
```
Shows deployment status and notes.

---

## Quick Screenshot Workflow

```bash
# Terminal 1 - Show all resources
kubectl get all

# Terminal 2 - Show metrics
curl http://localhost:8080/metrics | grep -E "users_created_total|posts_created_total"

# Browser 1 - Grafana
http://localhost:3000/d/wiki-creation-dashboard/

# Browser 2 - Prometheus Targets
http://localhost:9090/targets

# Terminal 3 - Create test data
for i in {1..5}; do
  curl -X POST http://localhost:8080/users \
    -H "Content-Type: application/json" \
    -d "{\"name\":\"User$i\"}" -s | jq
done
```

