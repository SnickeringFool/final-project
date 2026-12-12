#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

echo "== Start Minikube"
minikube status >/dev/null 2>&1 || minikube start --cpus=4 --memory=6g
kubectl config use-context minikube

echo "== ConfigMaps, deployments and services before"
kubectl get configmaps,deployments,services

echo "== Build webapp image"
minikube image build -t demo-webapp:1.0 .

echo "== Deploy"
for f in mysql-configmap pv pvc mysql-deployment service \
         nexus-deployment jenkins-deployment webapp-deployment; do
  kubectl apply -f "k8s/$f.yaml"
done

echo "== Wait for rollouts"
for d in mysql webapp jenkins nexus; do
  kubectl rollout status "deployment/$d" --timeout=900s
done

echo "== Check everything"
kubectl get configmap mysql-config
kubectl get deployment mysql jenkins nexus webapp
kubectl get service mysql-service jenkins nexus webapp
kubectl get pods,pv,pvc
echo "SUCCESS"
