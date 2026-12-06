#!/bin/bash
# ==============================================================================
# SCRIPT 01: REFINAMIENTO POLITICA WAF V2 (ENTORNO OFICIAL - GRUPO SN-2)
# Autor: Mauricio Martinez | Ejecucion: David Guzman | Validacion QA: Edwin Gomez
# Proyecto: proyecto-7-waf-shield-cloud | Politica: waf-shield-policy-v2
# ==============================================================================

set -e

PROJECT="proyecto-7-waf-shield-cloud"
POLICY="waf-shield-policy-v2"

echo "1. Detectando IP publica actual de Cloud Shell para autorizar pruebas..."
CURRENT_IP=$(curl -s ifconfig.me)
echo "   -> IP detectada: ${CURRENT_IP}/32"

gcloud compute security-policies rules update 2000 \
    --project="$PROJECT" \
    --security-policy="$POLICY" \
    --src-ip-ranges="${CURRENT_IP}/32" \
    --action=allow \
    --description="Permitir pruebas QA autorizadas desde Cloud Shell (${CURRENT_IP})"

echo "2. Creando Regla Prioridad 900 (XSS OWASP CRS 3.3) antes de SQLi (1000)..."
if gcloud compute security-policies rules describe 900 --project="$PROJECT" --security-policy="$POLICY" >/dev/null 2>&1; then
    gcloud compute security-policies rules update 900 \
        --project="$PROJECT" \
        --security-policy="$POLICY" \
        --expression="evaluatePreconfiguredWaf('xss-v33-stable')" \
        --action=deny-403 \
        --description="Proteccion XSS OWASP CRS 3.3 (Prioridad 900 - evita enmascaramiento por SQLi)"
else
    gcloud compute security-policies rules create 900 \
        --project="$PROJECT" \
        --security-policy="$POLICY" \
        --expression="evaluatePreconfiguredWaf('xss-v33-stable')" \
        --action=deny-403 \
        --description="Proteccion XSS OWASP CRS 3.3 (Prioridad 900 - evita enmascaramiento por SQLi)"
fi

echo "3. Eliminando regla redundante Prioridad 1100 (si existe)..."
gcloud compute security-policies rules delete 1100 \
    --project="$PROJECT" \
    --security-policy="$POLICY" \
    --quiet >/dev/null 2>&1 || true

echo "4. Actualizando Regla Prioridad 1000 (SQLi) excluyendo /comments (cierre FP V-05/R-05)..."
gcloud compute security-policies rules update 1000 \
    --project="$PROJECT" \
    --security-policy="$POLICY" \
    --expression="request.path != '/comments' && evaluatePreconfiguredWaf('sqli-v33-stable')" \
    --action=deny-403 \
    --description="Proteccion SQLi OWASP CRS 3.3 (Excluye /comments para evitar falso positivo)"

echo "5. Verificando estructura final de waf-shield-policy-v2..."
gcloud compute security-policies describe "$POLICY" \
    --project="$PROJECT" \
    --format="table(rules.priority, rules.action, rules.description)"

echo "Listo. Espera 15 segundos para propagacion global antes de correr 02_validacion_qa_r05.sh."