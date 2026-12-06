#!/usr/bin/env bash
set -euo pipefail

SANDBOX_PROJECT="waf-shield-esit-sn2-2026"
REGION="us-central1"
SERVICE="waf-sandbox-webapp"
POLICY="waf-sandbox-policy-f4"

gcloud compute forwarding-rules delete fr-sandbox-waf --project="$SANDBOX_PROJECT" --global --quiet
gcloud compute addresses delete ip-sandbox-waf --project="$SANDBOX_PROJECT" --global --quiet
gcloud compute target-http-proxies delete proxy-sandbox-waf --project="$SANDBOX_PROJECT" --quiet
gcloud compute url-maps delete um-sandbox-waf --project="$SANDBOX_PROJECT" --quiet
gcloud compute backend-services delete bs-sandbox-waf --project="$SANDBOX_PROJECT" --global --quiet
gcloud compute network-endpoint-groups delete neg-sandbox-waf --project="$SANDBOX_PROJECT" --region="$REGION" --quiet
gcloud compute security-policies delete "$POLICY" --project="$SANDBOX_PROJECT" --quiet
gcloud run services delete "$SERVICE" --project="$SANDBOX_PROJECT" --region="$REGION" --quiet

{
  echo "=== INVENTARIO FINAL DE RECURSOS (COMPROBANTE DE ELIMINACION) ==="
  echo "Proyecto: $SANDBOX_PROJECT | Fecha UTC: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "--- Servicios Cloud Run ---"
  gcloud run services list --project="$SANDBOX_PROJECT" 2>&1
  echo "--- Politicas Cloud Armor ---"
  gcloud compute security-policies list --project="$SANDBOX_PROJECT" 2>&1
  echo "--- Forwarding Rules ---"
  gcloud compute forwarding-rules list --project="$SANDBOX_PROJECT" 2>&1
  echo "--- IPs Estaticas ---"
  gcloud compute addresses list --project="$SANDBOX_PROJECT" 2>&1
} | tee ~/fase4-mauricio-github/evidencias/comprobante_eliminacion_inventario.txt
