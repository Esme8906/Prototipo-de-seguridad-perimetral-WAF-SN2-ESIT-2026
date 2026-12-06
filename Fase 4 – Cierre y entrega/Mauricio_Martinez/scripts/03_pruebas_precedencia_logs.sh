#!/usr/bin/env bash
# ==============================================================================
# SCRIPT 03: VALIDACION DE PRECEDENCIA THROTTLE VS FIRMAS Y LOGS NATIVOS
# Autor: Mauricio Martinez (@Mauricio-coder783)
# ==============================================================================
set -euo pipefail

SANDBOX_PROJECT="waf-shield-esit-sn2-2026"
POLICY="waf-sandbox-policy-f4"
SANDBOX_IP=$(gcloud compute addresses describe ip-sandbox-waf --project="$SANDBOX_PROJECT" --global --format="value(address)")

echo "=== ESCENARIO A: THROTTLE (P1000) ANTES DE SQLi (P2000) EN VENTANA DE 60s ==="
for i in {1..6}; do
    curl -s -o /dev/null -w "Req $i (normal): %{http_code}\n" "http://$SANDBOX_IP/"
done
curl -s -o /dev/null -w "Req 7 (SQLi bajo throttle P1000): %{http_code}\n" "http://$SANDBOX_IP/?id=1'%20OR%20'1'='1"

echo "=== ESCENARIO B: REORDENAMIENTO (SQLi P1000, XSS P1100, THROTTLE P2000) ==="
gcloud compute security-policies rules delete 1000 --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --quiet
gcloud compute security-policies rules delete 2000 --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --quiet
gcloud compute security-policies rules delete 3000 --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --quiet

gcloud compute security-policies rules create 1000 --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --expression="evaluatePreconfiguredWaf('sqli-v33-stable')" --action=deny-403 --description="P1000 SQLi"
gcloud compute security-policies rules create 1100 --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --expression="evaluatePreconfiguredWaf('xss-v33-stable')" --action=deny-403 --description="P1100 XSS"
gcloud compute security-policies rules create 2000 --project="$SANDBOX_PROJECT" --security-policy="$POLICY" --src-ip-ranges="*" --action=throttle --rate-limit-threshold-count=5 --rate-limit-threshold-interval-sec=60 --conform-action=allow --exceed-action=deny-429 --enforce-on-key=IP --description="P2000 Throttle 5 req/60s"

sleep 15
curl -s -o /dev/null -w "Prueba SQLi (P1000): %{http_code}\n" "http://$SANDBOX_IP/?id=1'%20OR%20'1'='1"
curl -s -o /dev/null -w "Prueba XSS (P1100): %{http_code}\n" "http://$SANDBOX_IP/?q=<script>alert(1)</script>"

echo "=== EXPORTANDO LOGS NATIVOS DE CLOUD LOGGING ==="
gcloud logging read "resource.type=\"http_load_balancer\"" \
    --project="$SANDBOX_PROJECT" \
    --limit=10 \
    --format="yaml(timestamp, httpRequest.requestUrl, httpRequest.status, jsonPayload.enforcedSecurityPolicy)" \
    > ~/fase4-mauricio-github/evidencias/logs_nativos_sandbox.yaml
cat ~/fase4-mauricio-github/evidencias/logs_nativos_sandbox.yaml
