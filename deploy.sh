#!/bin/bash
# ─────────────────────────────────────────────────────────────────────────────
# FBR Digital — Deploy para Google Cloud Run
# Uso: ./deploy.sh
# Pré-requisito: gcloud CLI instalado e autenticado
# ─────────────────────────────────────────────────────────────────────────────

set -e  # Para o script se qualquer comando falhar

# ──────────────────────────────────────────
# CONFIGURAÇÕES — ajuste antes de rodar
# ──────────────────────────────────────────
PROJECT_ID="seu-projeto-gcp"          # ID do projeto no Google Cloud
SERVICE_NAME="fbr-alpargatas-dashboard"
REGION="southamerica-east1"           # São Paulo — mais próximo do cliente
IMAGE="gcr.io/${PROJECT_ID}/${SERVICE_NAME}"

# ──────────────────────────────────────────
# 1. Autenticar e definir projeto
# ──────────────────────────────────────────
echo "→ Configurando projeto GCP: ${PROJECT_ID}"
gcloud config set project "${PROJECT_ID}"

# ──────────────────────────────────────────
# 2. Habilitar APIs necessárias
# ──────────────────────────────────────────
echo "→ Habilitando APIs..."
gcloud services enable \
  cloudbuild.googleapis.com \
  run.googleapis.com \
  containerregistry.googleapis.com

# ──────────────────────────────────────────
# 3. Build da imagem com Cloud Build
#    (não precisa ter Docker instalado localmente)
# ──────────────────────────────────────────
echo "→ Fazendo build da imagem: ${IMAGE}"
gcloud builds submit \
  --tag "${IMAGE}" \
  --timeout=5m \
  .

# ──────────────────────────────────────────
# 4. Deploy no Cloud Run
# ──────────────────────────────────────────
echo "→ Fazendo deploy no Cloud Run (região: ${REGION})"
gcloud run deploy "${SERVICE_NAME}" \
  --image "${IMAGE}" \
  --platform managed \
  --region "${REGION}" \
  --allow-unauthenticated \
  --port 8080 \
  --memory 128Mi \
  --cpu 1 \
  --min-instances 0 \
  --max-instances 3 \
  --timeout 30 \
  --concurrency 100

# ──────────────────────────────────────────
# 5. Exibir URL pública do serviço
# ──────────────────────────────────────────
echo ""
echo "✓ Deploy concluído!"
echo ""
URL=$(gcloud run services describe "${SERVICE_NAME}" \
  --platform managed \
  --region "${REGION}" \
  --format "value(status.url)")
echo "URL pública do dashboard: ${URL}"
echo ""
echo "Compartilhe esse link com o cliente Alpargatas."
