#!/bin/bash

set -Eeuo pipefail
umask 077

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="$(dirname "$SCRIPT_DIR")"

if [[ -d "$PACKAGE_ROOT/certificados" ]]; then
    DEFAULT_BASE="$PACKAGE_ROOT"
else
    DEFAULT_BASE="$HOME/waf-shield-f4-qa-r05"
fi

BASE="${WAF_QA_BASE:-$DEFAULT_BASE}"

mkdir -p "$BASE/resultados-qa"
OUT="$(mktemp -d "$BASE/resultados-qa/simulacion-XXXXXX")"

source "$SCRIPT_DIR/evaluate_case.sh"

PASSED=0
FAILED=0

run_test() {
    local ID="$1"
    local PRIORITY="$2"
    local HTTP="$3"
    local HTTP_RESULT="$4"
    local LOG_RESULT="$5"
    local LOG_JSON="$6"
    local EXPECTED="$7"
    local ACTUAL

    mkdir -p "$OUT/$ID"

    printf '%s\n' "$PRIORITY" \
        > "$OUT/$ID/prioridad-esperada.txt"

    printf '%s\n' "$HTTP" \
        > "$OUT/$ID/http-esperado.txt"

    printf '%s\n' "$HTTP_RESULT" \
        > "$OUT/$ID/resultado-http.txt"

    printf '%s\n' "$LOG_RESULT" \
        > "$OUT/$ID/resultado-logging.txt"

    printf '%s\n' "$LOG_JSON" \
        > "$OUT/$ID/cloud-armor.json"

    evaluate_case "$ID"

    ACTUAL="$(cat "$OUT/$ID/resultado-final.txt")"

    if [[ "$ACTUAL" == "$EXPECTED" ]]; then
        echo "$ID: TEST PASS"
        PASSED=$((PASSED + 1))
    else
        echo "$ID: TEST FAIL"
        echo "Esperado: $EXPECTED"
        echo "Obtenido: $ACTUAL"
        FAILED=$((FAILED + 1))
    fi
}

make_log() {
    jq -n \
        --argjson priority "$1" \
        --argjson status "$2" \
        --arg outcome "$3" \
        --arg signature "$4" '
        [{
            httpRequest: {
                status: $status
            },
            jsonPayload: {
                enforcedSecurityPolicy: {
                    name: "waf-shield-policy-v2",
                    priority: $priority,
                    outcome: $outcome,
                    preconfiguredExprIds:
                        (if $signature == ""
                         then null
                         else [$signature]
                         end)
                }
            }
        }]
    '
}

echo "=== PRUEBAS SIMULADAS DEL EVALUADOR QA ==="

run_test SIM-01 900 403 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 900 403 DENY firma-simulada-xss)" \
    PASS_HTTP_WAF

run_test SIM-02 1000 403 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 1000 403 DENY firma-simulada-sqli)" \
    PASS_HTTP_WAF

run_test SIM-03 900 403 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 1000 403 DENY firma-simulada-sqli)" \
    FAIL_ATRIBUCION_WAF

run_test SIM-04 2000 200 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 2000 200 ACCEPT "")" \
    PASS_HTTP_WAF

run_test SIM-05 2147483647 403 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 2147483647 403 DENY "")" \
    PASS_HTTP_WAF

run_test SIM-06 900 403 PASS_HTTP LOG_NO_CONFIRMADO \
    '[]' PENDIENTE_LOG

run_test SIM-07 900 403 ERROR_TRANSPORTE LOG_NO_CONFIRMADO \
    '[]' ERROR_TRANSPORTE

run_test SIM-08 900 403 FAIL_HTTP LOG_NO_CONFIRMADO \
    '[]' FAIL_HTTP

run_test SIM-09 900 403 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 900 403 DENY firma-simulada-sqli)" \
    FAIL_ATRIBUCION_WAF

run_test SIM-10 900 403 PASS_HTTP LOG_ENCONTRADO \
    "$(make_log 900 403 DENY "")" \
    FAIL_ATRIBUCION_WAF

echo "================================"
echo "Pruebas exitosas: $PASSED"
echo "Pruebas fallidas: $FAILED"
echo "Evidencias simuladas: $OUT"
echo "No se realizaron solicitudes HTTP."
echo "No se modificaron recursos GCP."

[[ "$FAILED" -eq 0 ]]
