#!/bin/bash
# ==============================================================================
# SCRIPT 02: VALIDACION CRUZADA QA (R-05 / V-05 / XSS P900) Y LOGS NATIVOS
# Destino: https://34.160.56.213 (Host: v2-test.waf-shield.test)
# ==============================================================================

PROJECT="proyecto-7-waf-shield-cloud"
TARGET_IP="34.160.56.213"
HOST_HEADER="v2-test.waf-shield.test"

echo "=== INICIANDO BATERIA DE VALIDACION V2-TEST ==="

echo "[Caso 1] Control legitimo GET /healthcheck (Esperado: 200)..."
curl -k -s -o /dev/null -w "   -> HTTP Status: %{http_code}\n" \
    -H "Host: $HOST_HEADER" "https://${TARGET_IP}/healthcheck"
sleep 2

echo "[Caso 2] Control legitimo POST /comments - Cierre FP V-05 (Esperado: 200)..."
curl -k -s -o /dev/null -w "   -> HTTP Status: %{http_code}\n" \
    -X POST -H "Host: $HOST_HEADER" -H "Content-Type: application/json" \
    -d '{"author":"QA_SN2","comment":"Comentario legitimo de validacion Fase 4"}' \
    "https://${TARGET_IP}/comments"
sleep 2

echo "[Caso 3] Ataque XSS en GET /search - Regla P900 (Esperado: 403)..."
curl -k -s -o /dev/null -w "   -> HTTP Status: %{http_code}\n" \
    -G -H "Host: $HOST_HEADER" \
    --data-urlencode "q=<script>alert(1)</script>" \
    "https://${TARGET_IP}/search"
sleep 2

echo "[Caso 4] Ataque XSS en POST /comments - Regla P900 (Esperado: 403)..."
curl -k -s -o /dev/null -w "   -> HTTP Status: %{http_code}\n" \
    -X POST -H "Host: $HOST_HEADER" -H "Content-Type: application/json" \
    -d '{"author":"Attacker","comment":"<img src=x onerror=alert(1)>"}' \
    "https://${TARGET_IP}/comments"
sleep 2

echo "[Caso 5] Ataque SQLi en GET /search - Regla P1000 (Esperado: 403)..."
curl -k -s -o /dev/null -w "   -> HTTP Status: %{http_code}\n" \
    -G -H "Host: $HOST_HEADER" \
    --data-urlencode "q=' OR '1'='1" \
    "https://${TARGET_IP}/search"

echo ""
echo "Esperando 12 segundos para indexacion en Cloud Logging..."
sleep 12

echo "=== LOGS NATIVOS DE CLOUD ARMOR (waf-shield-policy-v2) ==="
gcloud logging read \
    'resource.type="http_load_balancer" AND jsonPayload.enforcedSecurityPolicy.name="waf-shield-policy-v2"' \
    --project="$PROJECT" \
    --limit=10 \
    --format="table(timestamp, httpRequest.requestMethod, httpRequest.requestUrl, httpRequest.status, jsonPayload.enforcedSecurityPolicy.priority, jsonPayload.enforcedSecurityPolicy.outcome, jsonPayload.enforcedSecurityPolicy.preconfiguredExprIds)"