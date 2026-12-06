#!/usr/bin/env bash
# ==============================================================================
# SCRIPT 03: REFINAMIENTO R-05 (OPT-OUT FIRMAS SQLI EN /comments)
# Autor: Mauricio Martinez | Ejecucion: David Guzman | Validacion QA: Edwin Gomez
# Proyecto: proyecto-7-waf-shield-cloud | Politica: waf-shield-policy-v2
# ==============================================================================

set -euo pipefail

PROJECT="proyecto-7-waf-shield-cloud"
POLICY="waf-shield-policy-v2"
BACKUP_FILE="backup_${POLICY}_antes_r05_$(date +%Y%m%d_%H%M%S).yaml"

echo "1. Exportando respaldo de seguridad de $POLICY para rollback ($BACKUP_FILE)..."
gcloud compute security-policies export "$POLICY" \
    --project="$PROJECT" \
    --file-name="$BACKUP_FILE"

echo "2. Actualizando Regla P1000 (SQLi) con opt_out_rule_ids para firmas 942260, 942340, 942431 y 942432..."
gcloud compute security-policies rules update 1000 \
    --project="$PROJECT" \
    --security-policy="$POLICY" \
    --expression="evaluatePreconfiguredWaf('sqli-v33-stable', {'opt_out_rule_ids': ['owasp-crs-v030301-id942260-sqli', 'owasp-crs-v030301-id942340-sqli', 'owasp-crs-v030301-id942431-sqli', 'owasp-crs-v030301-id942432-sqli']})" \
    --action=deny-403 \
    --description="Proteccion SQLi OWASP CRS 3.3 (Opt-out 942260, 942340, 942431, 942432 por FP R-05)"

echo "3. Verificando expresion activa en la politica $POLICY..."
gcloud compute security-policies describe "$POLICY" \
    --project="$PROJECT" \
    --format="table(rules.priority, rules.action, rules.match.expr.expression, rules.description)"

echo "Listo. Regla P1000 refinada con respaldo previo. Se puede ejecutar la validacion R-05 desde QA Gateway (35.254.100.4)."