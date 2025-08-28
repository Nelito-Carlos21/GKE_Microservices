#!/bin/bash
set -euo pipefail
PROJECT_ID=$(gcloud config get-value project)
if [ -z "$PROJECT_ID" ]; then
  echo "Defina o projeto: gcloud config set project PROJECT_ID"
  exit 1
fi

IMAGE_A=gcr.io/$PROJECT_ID/service-a:latest
IMAGE_B=gcr.io/$PROJECT_ID/service-b:latest

echo "Buildando imagens..."
docker build -t $IMAGE_A ./service-a
docker build -t $IMAGE_B ./service-b

echo "Fazendo push..."
docker push $IMAGE_A
docker push $IMAGE_B

echo "Aplicando manifests..."
kubectl apply -f k8s/namespace.yaml
kubectl set image -n gke-micro deployment/service-a service-a=$IMAGE_A || kubectl apply -f k8s/service-a-deployment.yaml
kubectl set image -n gke-micro deployment/service-b service-b=$IMAGE_B || kubectl apply -f k8s/service-b-deployment.yaml
kubectl apply -f k8s/
echo "Deploy concluído."
