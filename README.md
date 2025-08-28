# GKE Microservices Example

Este repositório contém dois microsserviços simples (service-a e service-b) e manifests Kubernetes para deploy em um cluster GKE (Standard ou Autopilot).

## Conteúdo
- `service-a/` - microsserviço Flask (porta 8080)
- `service-b/` - microsserviço Flask (porta 8081)
- `k8s/` - manifests Kubernetes (Namespace, Deployments, Services, HPA)
- `cloudbuild.yaml` - (opcional) Cloud Build config para construir e enviar imagens
- `Makefile` e `deploy.sh` - helpers para build/push/deploy

## Requisitos
- gcloud SDK instalado e autenticado (`gcloud auth login`)
- kubectl instalado
- Docker (se for buildar localmente) ou Cloud Build para builds na nuvem
- Permissões para criar clusters GKE e registrar imagens no Artifact Registry / Container Registry

## Passo-a-passo resumido

1. Ative APIs:
```bash
gcloud services enable container.googleapis.com     containerregistry.googleapis.com     artifactregistry.googleapis.com     compute.googleapis.com
```

2. Crie o cluster (escolha *Standard* ou *Autopilot*)

- Autopilot:
```bash
gcloud container clusters create-auto my-cluster-autopilot --region=us-central1
```

- Standard:
```bash
gcloud container clusters create my-cluster-standard   --zone=us-central1-a   --num-nodes=2   --machine-type=e2-medium
```

3. Configure `kubectl` para o cluster:
```bash
gcloud container clusters get-credentials my-cluster-standard --zone=us-central1-a
# ou, para autopilot:
gcloud container clusters get-credentials my-cluster-autopilot --region=us-central1
```

4. Defina o projeto e tag para imagens:
```bash
export PROJECT_ID=$(gcloud config get-value project)
export REGION=us-central1
export REPO=gke-microservices
```

5. Build e push (local Docker):
```bash
# build & push service-a
docker build -t gcr.io/$PROJECT_ID/service-a:latest ./service-a
docker push gcr.io/$PROJECT_ID/service-a:latest

# build & push service-b
docker build -t gcr.io/$PROJECT_ID/service-b:latest ./service-b
docker push gcr.io/$PROJECT_ID/service-b:latest
```
Ou use `make build-push` (veja Makefile).

6. Atualize os manifests em `k8s/` se necessário (tags de imagem) e aplique:
```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/service-a-deployment.yaml
kubectl apply -f k8s/service-a-service.yaml
kubectl apply -f k8s/service-b-deployment.yaml
kubectl apply -f k8s/service-b-service.yaml
kubectl apply -f k8s/hpa-service-a.yaml   # opcional
```

7. Verifique:
```bash
kubectl get pods -n gke-micro
kubectl get svc -n gke-micro
```

## Notas importantes sobre Autopilot
- Em Autopilot você não controla nós, e há restrições (por exemplo, DaemonSets não são permitidos).
- Garanta que seus containers declarem requests/limits de CPU e memória (os manifests já incluem).

## Estrutura de pastas
```
.
├── README.md
├── Makefile
├── deploy.sh
├── cloudbuild.yaml
├── service-a/
└── service-b/
└── k8s/
```

Boa sorte!