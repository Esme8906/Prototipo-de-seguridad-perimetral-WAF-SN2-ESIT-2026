#!/bin/bash
# ==========================================================
# WAF SHIELD CLOUD - ESIT - SN-2 - FASE 4
# SCRIPT 02: VALIDACION CRUZADA QA R-05
# Autor original: Mauricio
# Complemento infraestructura: David Guzman
# Validacion QA: Edwin
# ==========================================================

set -Eeuo pipefail
umask 077

PROJECT="proyecto-7-waf-shield-cloud"
POLICY="waf-shield-policy-v2"
TARGET_IP="34.160.56.213"
HOST_HEADER="v2-test.waf-shield.test"


SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="$(dirname "$SCRIPT_DIR")"

if [[ -d "$PACKAGE_ROOT/certificados" ]]; then
    DEFAULT_BASE="$PACKAGE_ROOT"
else
    DEFAULT_BASE="$HOME/waf-shield-f4-qa-r05"
fi

BASE="${WAF_QA_BASE:-$DEFAULT_BASE}"

if [[ -r "$PACKAGE_ROOT/certificados/waf-shield-ssl-cert-f4.crt" ]]; then
    DEFAULT_CERT="$PACKAGE_ROOT/certificados/waf-shield-ssl-cert-f4.crt"
else
    DEFAULT_CERT="$HOME/waf-shield-tls-f4-20261201/waf-shield-ssl-cert-f4.crt"
fi

CERT="${QA_CERT:-$DEFAULT_CERT}"

MODE="${1:---check}"
QA_IP="${2:-}"
AUTHORIZATION="${3:-}"

case "$MODE" in
    --check) ;;

    --run|--deny-check)
        if [[ -z "$QA_IP" ]]; then
            echo "ERROR: IP QA no confirmada."
            exit 1
        fi

        if [[ "$AUTHORIZATION" != "--authorized" ]]; then
            echo "ERROR: ejecucion QA sin autorizacion."
            exit 1
        fi
        ;;

    *)
        echo "ERROR: modo no reconocido."
        exit 1
        ;;
esac

RUN_ID="SN2-F4-$(date -u +%Y%m%dT%H%M%SZ)-$$"
OUT="$BASE/resultados-qa/$RUN_ID"

mkdir -p "$OUT"

exec > >(tee -a "$OUT/ejecucion.log") 2>&1

trap 'echo "ERROR: linea $LINENO. Evidencias: $OUT"' ERR

echo "=== VALIDACION CRUZADA QA R-05 ==="
echo "Proyecto: $PROJECT"
echo "Politica: $POLICY"
echo "Modo: $MODE"
echo "Identificador: $RUN_ID"

echo "1. Verificando dependencias..."

for TOOL in gcloud curl jq openssl sha256sum python3; do
    command -v "$TOOL" >/dev/null
    echo "$TOOL: OK"
done

echo "2. Verificando certificado..."

test -r "$CERT"

openssl x509 -in "$CERT" \
    -noout -subject -issuer -dates \
    -fingerprint -sha256 \
    > "$OUT/certificado.txt"

openssl x509 -in "$CERT" -noout -checkend 0

cat "$OUT/certificado.txt"

echo "3. Consultando politica WAF V2..."

gcloud compute security-policies describe "$POLICY" \
    --project="$PROJECT" \
    --format=json > "$OUT/politica-raw.json"

jq -e '
    if type == "array" and length == 1 then .[0]
    elif type == "object" then .
    else error("Formato JSON inesperado")
    end
    | select(.name == "waf-shield-policy-v2")
' "$OUT/politica-raw.json" > "$OUT/politica.json"

jq -r '.rules[] |
    [.priority, .action, (.description // "")]
    | @tsv' "$OUT/politica.json"

echo "4. Verificando conexion TLS..."

openssl s_client \
    -connect "${TARGET_IP}:443" \
    -servername "$HOST_HEADER" \
    -CAfile "$CERT" \
    -verify_hostname "$HOST_HEADER" \
    -verify_return_error \
    -brief </dev/null \
    > "$OUT/tls.txt" 2>&1

cat "$OUT/tls.txt"

echo "5. Verificando disponibilidad para QA..."

for PRIORITY in 900 2000; do
    if jq -e --argjson p "$PRIORITY" \
        'any(.rules[]; .priority == $p)' \
        "$OUT/politica.json" >/dev/null; then
        echo "P$PRIORITY: EXISTE"
    else
        echo "P$PRIORITY: PENDIENTE DE IMPLEMENTACION"
    fi
done

echo "6. Verificando acceso a Cloud Logging..."

gcloud logging read \
    'resource.type="http_load_balancer" AND jsonPayload.enforcedSecurityPolicy.name="waf-shield-policy-v2"' \
    --project="$PROJECT" \
    --freshness=7d \
    --limit=1 \
    --format=json > "$OUT/logging-check.json"

jq -e 'type == "array"' \
    "$OUT/logging-check.json" >/dev/null

echo "Consulta Cloud Logging: OK"


# Funciones de ejecucion QA.
# No se invocan durante --check.

execute_case() {
    local CASE_ID="$1"
    local EXPECTED_HTTP="$2"
    local EXPECTED_PRIORITY="$3"

    shift 3

    local CASE_DIR="$OUT/$CASE_ID"
    local CASE_AGENT="$RUN_ID-$CASE_ID"
    local HTTP_CODE
    local CURL_RC=0

    mkdir -p "$CASE_DIR"

    date -u +%Y-%m-%dT%H:%M:%SZ \
        > "$CASE_DIR/inicio-utc.txt"

    printf '%s\n' "$CASE_AGENT" \
        > "$CASE_DIR/user-agent.txt"

    printf '%s\n' "$EXPECTED_HTTP" \
        > "$CASE_DIR/http-esperado.txt"

    printf '%s\n' "$EXPECTED_PRIORITY" \
        > "$CASE_DIR/prioridad-esperada.txt"

    HTTP_CODE="$(curl --disable -4 \
        --silent --show-error \
        --cacert "$CERT" \
        --resolve "${HOST_HEADER}:443:${TARGET_IP}" \
        --noproxy "$HOST_HEADER" \
        --connect-timeout 10 \
        --max-time 30 \
        --user-agent "$CASE_AGENT" \
        --dump-header "$CASE_DIR/headers.txt" \
        --output "$CASE_DIR/body.txt" \
        --write-out '%{http_code}' \
        "$@" 2>"$CASE_DIR/curl-error.txt")" \
        || CURL_RC=$?

    printf '%s\n' "$HTTP_CODE" \
        > "$CASE_DIR/http-real.txt"

    printf '%s\n' "$CURL_RC" \
        > "$CASE_DIR/curl-exit-code.txt"

    if [[ "$CURL_RC" -ne 0 ]]; then
        echo "ERROR_TRANSPORTE" \
            > "$CASE_DIR/resultado-http.txt"
    elif [[ "$HTTP_CODE" == "$EXPECTED_HTTP" ]]; then
        echo "PASS_HTTP" \
            > "$CASE_DIR/resultado-http.txt"
    else
        echo "FAIL_HTTP" \
            > "$CASE_DIR/resultado-http.txt"
    fi

    echo "$CASE_ID: HTTP $HTTP_CODE"
}

collect_case_logs() {
    local CASE_ID="$1"
    local CASE_DIR="$OUT/$CASE_ID"
    local CASE_AGENT
    local START_TIME
    local FILTER

    CASE_AGENT="$(cat "$CASE_DIR/user-agent.txt")"
    START_TIME="$(cat "$CASE_DIR/inicio-utc.txt")"

    FILTER="resource.type=\"http_load_balancer\""
    FILTER+=" AND jsonPayload.enforcedSecurityPolicy.name=\"$POLICY\""
    FILTER+=" AND httpRequest.userAgent=\"$CASE_AGENT\""
    FILTER+=" AND timestamp>=\"$START_TIME\""

    for ATTEMPT in 1 2 3 4 5 6; do

        echo "$CASE_ID: Consulta de logs $ATTEMPT/6"

        if gcloud logging read "$FILTER" \
            --project="$PROJECT" \
            --limit=20 \
            --format=json > "$CASE_DIR/cloud-armor.json" \
            2>>"$CASE_DIR/logging-error.txt"; then

            if jq -e 'type == "array" and length > 0' \
                "$CASE_DIR/cloud-armor.json" >/dev/null; then

                echo "LOG_ENCONTRADO" \
                    > "$CASE_DIR/resultado-logging.txt"

                return 0
            fi
        fi

        if [[ "$ATTEMPT" -lt 6 ]]; then
            sleep 10
        fi
    done

    echo "LOG_NO_CONFIRMADO" \
        > "$CASE_DIR/resultado-logging.txt"
}

evaluate_case() {
    local CASE_ID="$1"
    local CASE_DIR="$OUT/$CASE_ID"
    local EXPECTED_PRIORITY
    local EXPECTED_HTTP
    local EXPECTED_OUTCOME
    local RESULT

    EXPECTED_PRIORITY="$(cat \
        "$CASE_DIR/prioridad-esperada.txt")"

    EXPECTED_HTTP="$(cat \
        "$CASE_DIR/http-esperado.txt")"

    EXPECTED_OUTCOME="DENY"

    if [[ "$EXPECTED_PRIORITY" == "2000" ]]; then
        EXPECTED_OUTCOME="ACCEPT"
    fi

    if [[ "$(cat "$CASE_DIR/resultado-http.txt")" != "PASS_HTTP" ]]; then

        RESULT="$(cat "$CASE_DIR/resultado-http.txt")"

    elif [[ "$(cat "$CASE_DIR/resultado-logging.txt")" != "LOG_ENCONTRADO" ]]; then

        RESULT="PENDIENTE_LOG"

    elif jq -e \
        --argjson priority "$EXPECTED_PRIORITY" \
        --argjson status "$EXPECTED_HTTP" \
        --arg outcome "$EXPECTED_OUTCOME" '
        any(.[];
            .httpRequest.status == $status
            and .jsonPayload.enforcedSecurityPolicy.priority == $priority
            and .jsonPayload.enforcedSecurityPolicy.outcome == $outcome
            and (
                if $priority == 900 then
                    any(
                        (.jsonPayload.enforcedSecurityPolicy.preconfiguredExprIds // [])[];
                        endswith("-xss")
                    )
                elif $priority == 1000 then
                    any(
                        (.jsonPayload.enforcedSecurityPolicy.preconfiguredExprIds // [])[];
                        endswith("-sqli")
                    )
                else true
                end
            ))
    ' "$CASE_DIR/cloud-armor.json" >/dev/null; then

        RESULT="PASS_HTTP_WAF"

    else

        RESULT="FAIL_ATRIBUCION_WAF"

    fi

    echo "$RESULT" > "$CASE_DIR/resultado-final.txt"

    echo "$CASE_ID: $RESULT"
}


verify_qa_readiness() {
    local QA_IP="${1:-}"

    echo "Verificando condiciones de ejecucion QA..."

    if [[ -z "$QA_IP" ]]; then
        echo "ERROR: IP QA no confirmada."
        return 1
    fi

    jq -e \
        --arg ip "${QA_IP}/32" \
        --arg xss "evaluatePreconfiguredWaf('xss-v33-stable')" \
        --arg sqli "evaluatePreconfiguredWaf('sqli-v33-stable')" \
        '
        .name == "waf-shield-policy-v2"
        and ([.rules[].priority] | sort)
            == [900, 1000, 1100, 2000, 2147483647]
        and any(.rules[];
            .priority == 900
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.expr.expression == $xss)
        and any(.rules[];
            .priority == 1000
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.expr.expression == $sqli)
        and any(.rules[];
            .priority == 1100
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.expr.expression == $xss)
        and any(.rules[];
            .priority == 2000
            and .action == "allow"
            and (.preview // false) == false
            and .match.config.srcIpRanges == [$ip])
        and any(.rules[];
            .priority == 2147483647
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.config.srcIpRanges == ["*"])
        ' "$OUT/politica.json" >/dev/null || return 1

    echo "Configuracion inicial QA: OK"
    echo "IP registrada en P2000: $QA_IP"
}

verify_execution_origin() {

    python3 - "$QA_IP" <<'IPCHECK'
import ipaddress
import sys

ip = ipaddress.IPv4Address(sys.argv[1])

if not ip.is_global or ip.is_multicast:
    raise SystemExit("ERROR: IPv4 publica no valida")
IPCHECK

    local CURRENT_IP

    CURRENT_IP="$(curl -4 -fsS \
        --noproxy '*' \
        --connect-timeout 10 \
        --max-time 20 \
        https://api.ipify.org)"

    printf '%s\n' "$CURRENT_IP" \
        > "$OUT/ip-origen-observada.txt"

    echo "IP QA registrada: $QA_IP"
    echo "IP origen observada: $CURRENT_IP"

    case "$MODE" in
        --run)
            if [[ "$CURRENT_IP" != "$QA_IP" ]]; then
                echo "ERROR: origen diferente a IP QA."
                return 1
            fi
            ;;

        --deny-check)
            if [[ "$CURRENT_IP" == "$QA_IP" ]]; then
                echo "ERROR: se requiere origen no permitido."
                return 1
            fi
            ;;
    esac

    echo "Verificacion preliminar de origen: OK"
}

run_qa_case() {
    local CASE_ID="$1"

    execute_case "$@"
    collect_case_logs "$CASE_ID"
    evaluate_case "$CASE_ID"
}

generate_qa_summary() {
    local CASE_ID
    local RESULT
    local CASE_DIR

    printf 'ID,HTTP_Esperado,HTTP_Real,Prioridad_Esperada,Resultado\n' \
        > "$OUT/resumen-qa.csv"

    for CASE_ID in QA-01 QA-02 QA-03 QA-04 \
                   QA-05 QA-06 QA-07 QA-08; do

        CASE_DIR="$OUT/$CASE_ID"

        if [[ -f "$CASE_DIR/resultado-final.txt" ]]; then

            RESULT="$(cat "$CASE_DIR/resultado-final.txt")"

            printf '%s,%s,%s,%s,%s\n' \
                "$CASE_ID" \
                "$(cat "$CASE_DIR/http-esperado.txt")" \
                "$(cat "$CASE_DIR/http-real.txt")" \
                "$(cat "$CASE_DIR/prioridad-esperada.txt")" \
                "$RESULT" >> "$OUT/resumen-qa.csv"

        else

            printf '%s,,,,PENDIENTE\n' "$CASE_ID" \
                >> "$OUT/resumen-qa.csv"

        fi
    done

    cat "$OUT/resumen-qa.csv"
}

echo "7. Generando matriz de pruebas..."

cat > "$OUT/matriz-qa.csv" <<'CSV'
ID,Metodo,Endpoint,Control,HTTP_Esperado,Prioridad_Esperada,Estado
QA-01,GET,/healthcheck,Legitimo,200,2000,PENDIENTE
QA-02,POST,/comments,Legitimo,200,2000,PENDIENTE
QA-03,GET,/search,XSS,403,900,PENDIENTE
QA-04,POST,/comments,XSS,403,900,PENDIENTE
QA-05,GET,/search,SQLi,403,1000,PENDIENTE
QA-06,GET,/search,Legitimo,200,2000,PENDIENTE
QA-07,POST,/comments,SQLi,403,1000,PENDIENTE
QA-08,GET,/search,IP no autorizada,403,2147483647,PENDIENTE
CSV

cat "$OUT/matriz-qa.csv"

if [[ "$MODE" == "--check" ]]; then

    echo "PREVALIDACION QA COMPLETADA"
    echo "No se ejecutaron solicitudes HTTP de prueba."
    echo "No se modificaron recursos GCP."
    echo "Evidencias: $OUT"

    exit 0

fi

echo "8. Verificando condiciones QA..."

verify_qa_readiness "$QA_IP"
verify_execution_origin

printf '%s\n' \
    "Modo: $MODE" \
    "IP QA: $QA_IP" \
    "Autorizacion: declarada por el operador" \
    > "$OUT/autorizacion-operador.txt"

echo "Condiciones preliminares verificadas."

echo "9. Ejecutando bateria QA autorizada..."

TARGET_URL="https://${HOST_HEADER}"

case "$MODE" in

    --run)

        run_qa_case QA-01 200 2000 \
            "${TARGET_URL}/healthcheck"

        run_qa_case QA-02 200 2000 \
            -X POST \
            -H "Content-Type: application/json" \
            -d '{"author":"QA_SN2","comment":"Comentario legitimo de validacion Fase 4"}' \
            "${TARGET_URL}/comments"

        run_qa_case QA-03 403 900 \
            -G \
            --data-urlencode "q=<script>alert(1)</script>" \
            "${TARGET_URL}/search"

        run_qa_case QA-04 403 900 \
            -X POST \
            -H "Content-Type: application/json" \
            -d '{"author":"Attacker","comment":"<img src=x onerror=alert(1)>"}' \
            "${TARGET_URL}/comments"

        run_qa_case QA-05 403 1000 \
            -G \
            --data-urlencode "q=' OR '1'='1" \
            "${TARGET_URL}/search"

        run_qa_case QA-06 200 2000 \
            -G \
            --data-urlencode "q=hello" \
            "${TARGET_URL}/search"

        echo "QA-07: pendiente de definicion con el equipo."
        echo "QA-08: requiere origen independiente."

        EXPECTED_CASES=6
        ;;

    --deny-check)

        run_qa_case QA-08 403 2147483647 \
            -G \
            --data-urlencode "q=hello" \
            "${TARGET_URL}/search"

        EXPECTED_CASES=1
        ;;

esac

echo "10. Consolidando resultados QA..."

generate_qa_summary

echo "Evidencias: $OUT"

if awk -F, -v expected="$EXPECTED_CASES" '
    NR > 1 && $5 != "PENDIENTE" {
        executed++
        if ($5 == "PASS_HTTP_WAF") passed++
    }
    END {
        printf "Ejecutadas: %d/%d\n", executed, expected
        printf "Aprobadas: %d/%d\n", passed, expected
        exit !(executed == expected && passed == expected)
    }
' "$OUT/resumen-qa.csv"; then

    echo "CASOS DEL MODO EJECUTADO: PASS"
    echo "Esto no representa el cierre completo de R-05."
    exit 0

else

    echo "QA REQUIERE REVISION"
    exit 1

fi
