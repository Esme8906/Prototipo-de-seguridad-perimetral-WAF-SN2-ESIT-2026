#!/bin/bash
# ==============================================================================
# SCRIPT 03: REFINAMIENTO R-05 (OPT-OUT FIRMAS SQLI EN /comments)
# Autor: Mauricio Martinez | Ejecucion: David Guzman | Validacion QA: Edwin Gomez
# Proyecto: proyecto-7-waf-shield-cloud | Politica: waf-shield-policy-v2
# ==============================================================================

set -e

PROJECT="proyecto-7-waf-shield-cloud"
POLICY="waf-shield-policy-v2"

echo "1. Actualizando Regla P1000 (SQLi) con opt_out_rule_ids para firmas 942260, 942340 y 942431..."
gcloud compute security-policies rules update 1000 \
    --project="$PROJECT" \
    --security-policy="$POLICY" \
    --expression="evaluatePreconfiguredWaf('sqli-v33-stable', {'opt_out_rule_ids': ['owasp-crs-v030301-id942260-sqli', 'owasp-crs-v030301-id942340-sqli', 'owasp-crs-v030301-id942431-sqli']})" \
    --action=deny-403 \
    --description="Proteccion SQLi OWASP CRS 3.3 (Opt-out 942260, 942340, 942431 por FP R-05)"

echo "2. Verificando expresion activa en la politica waf-shield-policy-v2..."
gcloud compute security-policies describe "$POLICY" \
    --project="$PROJECT" \
    --format="table(rules.priority, rules.action, rules.match.expr.expression, rules.description)"

echo "Listo. Edwin puede ejecutar la comprobacion final de R-05 desde la IP DE Edwin."