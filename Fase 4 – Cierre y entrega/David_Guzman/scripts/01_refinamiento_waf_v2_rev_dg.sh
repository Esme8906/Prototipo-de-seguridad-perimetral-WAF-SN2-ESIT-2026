#!/bin/bash
# ==========================================================
# WAF SHIELD CLOUD - ESIT - SN-2 - FASE 4
# SCRIPT 01: REFINAMIENTO WAF V2
# Autor original: Mauricio
# Complemento infraestructura: David Guzman
# Validacion QA: Edwin
# ==========================================================

set -Eeuo pipefail
umask 077

PROJECT="proyecto-7-waf-shield-cloud"
POLICY="waf-shield-policy-v2"
MODE="${1:---check}"
QA_IP="${2:-}"
AUTHORIZATION="${3:-}"

if [[ "$MODE" == "--apply" ]]; then
    if [[ -z "$QA_IP" ]]; then
        echo "ERROR: APPLY requiere IP QA confirmada."
        exit 1
    fi

    if [[ "$AUTHORIZATION" != "--authorized" ]]; then
        echo "ERROR: APPLY requiere autorizacion explicita."
        exit 1
    fi
fi

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_ROOT="$(dirname "$SCRIPT_DIR")"

if [[ -d "$PACKAGE_ROOT/certificados" ]]; then
    DEFAULT_BASE="$PACKAGE_ROOT"
else
    DEFAULT_BASE="$HOME/waf-shield-f4-qa-r05"
fi

BASE="${WAF_QA_BASE:-$DEFAULT_BASE}"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="$BASE/resultados-qa/refinamiento-$STAMP-$$"

mkdir -p "$OUT"

exec > >(tee -a "$OUT/ejecucion.log") 2>&1

trap 'echo "ERROR: linea $LINENO. Revisar evidencias en $OUT"' ERR

echo "=== REFINAMIENTO WAF V2 ==="
echo "Proyecto: $PROJECT"
echo "Politica: $POLICY"
echo "Modo: $MODE"
echo "Fecha UTC: $STAMP"

case "$MODE" in
    --check|--apply) ;;
    *)
        echo "ERROR: modo no reconocido"
        exit 1
        ;;
esac

echo "1. Verificando dependencias..."

for TOOL in gcloud curl jq python3 sha256sum; do
    command -v "$TOOL" >/dev/null
done

echo "2. Consultando politica actual..."

gcloud compute security-policies describe "$POLICY" \
    --project="$PROJECT" \
    --format=json > "$OUT/politica-actual-raw.json"

jq -e '
    if type == "array" then
        if length == 1 then .[0]
        else error("Cantidad inesperada de politicas")
        end
    elif type == "object" then .
    else error("Formato JSON inesperado")
    end
    | if .name == "waf-shield-policy-v2"
        and (.rules | type) == "array"
      then .
      else error("Politica o estructura incorrecta")
      end
' "$OUT/politica-actual-raw.json" > "$OUT/politica-actual.json"


jq -r '.rules[] |
    [.priority, .action, (.preview // false),
    (.description // "")] | @tsv' \
    "$OUT/politica-actual.json"

echo "3. Verificando controles de seguridad..."

jq -e '
    any(.rules[];
        .priority == 2147483647
        and .action == "deny(403)"
        and (.preview // false) == false
        and .match.config.srcIpRanges == ["*"])
' "$OUT/politica-actual.json" >/dev/null

echo "Default DENY: OK"

jq -e '
    any(.rules[];
        .priority == 1000
        and .action == "deny(403)"
        and (.preview // false) == false
        and .match.expr.expression ==
        "evaluatePreconfiguredWaf('\''sqli-v33-stable'\'')")
' "$OUT/politica-actual.json" >/dev/null

echo "Proteccion SQLi original: OK"

echo "4. Verificando prioridades existentes..."

for PRIORITY in 900 1000 1100 2000; do
    if jq -e --argjson p "$PRIORITY" \
        'any(.rules[]; .priority == $p)' \
        "$OUT/politica-actual.json" >/dev/null; then
        echo "Prioridad $PRIORITY: EXISTE"
    else
        echo "Prioridad $PRIORITY: NO EXISTE"
    fi
done

echo "5. Verificando IP para QA..."

if [[ -z "$QA_IP" ]]; then
    QA_IP="$(curl -4 -fsS \
        --connect-timeout 10 \
        --max-time 20 \
        https://api.ipify.org)"
fi

python3 - "$QA_IP" <<'PY'
import ipaddress
import sys

ip = ipaddress.IPv4Address(sys.argv[1])

if not ip.is_global:
    raise SystemExit("ERROR: IPv4 no publica")

print("IPv4 publica valida")
PY

echo "IP propuesta para QA: $QA_IP/32"


# Funciones de implementacion controlada.
# No se invocan durante el modo --check.

backup_policies() {
    echo "Generando respaldos previos..."

    gcloud compute security-policies export \
        waf-shield-policy \
        --project="$PROJECT" \
        --file-name="$OUT/waf-v1-pre-change.yaml" \
        --file-format=yaml || return 1

    gcloud compute security-policies export \
        "$POLICY" \
        --project="$PROJECT" \
        --file-name="$OUT/waf-v2-pre-change.yaml" \
        --file-format=yaml || return 1

    (
        cd "$OUT" || return 1
        sha256sum waf-v1-pre-change.yaml \
            waf-v2-pre-change.yaml > SHA256SUMS-backups || return 1

        sha256sum -c SHA256SUMS-backups
    )
}

create_xss_p900() {
    echo "Creando proteccion XSS P900..."

    gcloud compute security-policies rules create 900 \
        --project="$PROJECT" \
        --security-policy="$POLICY" \
        --expression="evaluatePreconfiguredWaf('xss-v33-stable')" \
        --action=deny-403 \
        --description="SN2 F4 - Proteccion XSS P900"
}

create_qa_p2000() {
    echo "Creando autorizacion temporal QA..."

    gcloud compute security-policies rules create 2000 \
        --project="$PROJECT" \
        --security-policy="$POLICY" \
        --src-ip-ranges="${QA_IP}/32" \
        --action=allow \
        --description="SN2 F4 R05 - QA temporal ${QA_IP}"
}

capture_policy_state() {
    gcloud compute security-policies describe "$POLICY" \
        --project="$PROJECT" \
        --format=json > "$OUT/politica-posterior-raw.json" || return 1
}


verify_pre_change_state() {
    echo "Verificando estado previo de WAF V2..."

    gcloud compute security-policies describe "$POLICY" \
        --project="$PROJECT" \
        --format=json > "$OUT/pre-change-raw.json" || return 1

    jq -e '
        if type == "array" and length == 1 then .[0]
        elif type == "object" then .
        else error("Formato inesperado")
        end
    ' "$OUT/pre-change-raw.json" > "$OUT/pre-change.json" || return 1

    jq -e --slurpfile initial "$OUT/politica-actual.json" '
        .name == $initial[0].name
        and .fingerprint == $initial[0].fingerprint
        and .rules == $initial[0].rules
        and .advancedOptionsConfig == $initial[0].advancedOptionsConfig
    ' "$OUT/pre-change.json" >/dev/null || return 1

    echo "Configuracion sin cambios detectados: OK"

    jq -e '
        ([.rules[].priority] | sort)
        == [1000, 1100, 2147483647]
    ' "$OUT/pre-change.json" >/dev/null || return 1

    echo "Prioridades disponibles: OK"

    jq -e --arg expression \
        "evaluatePreconfiguredWaf('xss-v33-stable')" '
        any(.rules[];
            .priority == 1100
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.expr.expression == $expression)
    ' "$OUT/pre-change.json" >/dev/null || return 1

    echo "Proteccion XSS original: OK"
}

# Estado previo verificado dentro de apply_refinement.


verify_post_change_state() {
    echo "Verificando configuracion posterior..."

    capture_policy_state || return 1

    jq -e '
        if type == "array" and length == 1 then .[0]
        elif type == "object" then .
        else error("Formato inesperado")
        end
    ' "$OUT/politica-posterior-raw.json" \
        > "$OUT/politica-posterior.json" || return 1

    jq -e \
        --slurpfile initial "$OUT/pre-change.json" \
        --arg ip "${QA_IP}/32" \
        --arg xss "evaluatePreconfiguredWaf('xss-v33-stable')" '
        .name == $initial[0].name
        and .advancedOptionsConfig ==
            $initial[0].advancedOptionsConfig
        and ([.rules[].priority] | sort) ==
            [900, 1000, 1100, 2000, 2147483647]
        and (
            [.rules[] |
                select(.priority != 900 and .priority != 2000)]
            | sort_by(.priority)
        ) == ($initial[0].rules | sort_by(.priority))
        and any(.rules[];
            .priority == 900
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.expr.expression == $xss)
        and any(.rules[];
            .priority == 2000
            and .action == "allow"
            and (.preview // false) == false
            and .match.config.srcIpRanges == [$ip])
    ' "$OUT/politica-posterior.json" >/dev/null || return 1

    echo "P900 XSS: OK"
    echo "P2000 QA: OK"
    echo "Reglas originales conservadas: OK"
    echo "Verificacion posterior: OK"
}

record_partial_failure() {
    echo "ATENCION: posible implementacion parcial."
    echo "No continuar con modificaciones adicionales."
    echo "Consultar el estado real de WAF V2."
    echo "Revisar respaldos y evidencias en $OUT."

    gcloud compute security-policies describe "$POLICY" \
        --project="$PROJECT" \
        --format=json > "$OUT/estado-fallo-parcial.json" \
        || echo "No fue posible consultar el estado."

    printf '%s\n' \
        "ESTADO: REQUIERE REVISION MANUAL" \
        "No ejecutar nuevamente APPLY sin verificar." \
        "No eliminar reglas sin confirmar su origen." \
        > "$OUT/recuperacion-pendiente.txt"
}


# Flujo de implementacion pendiente de autorizacion.
# No se invoca desde --check.


verify_xss_p900() {
    echo "Verificando P900 antes de autorizar QA..."

    gcloud compute security-policies describe "$POLICY" \
        --project="$PROJECT" \
        --format=json > "$OUT/p900-verificacion.json" \
        || return 1

    jq -e \
        --arg expression "evaluatePreconfiguredWaf('xss-v33-stable')" \
        '
        (if type == "array" and length == 1
         then .[0]
         else .
         end)
        | .name == "waf-shield-policy-v2"
        and ([.rules[].priority] | sort)
            == [900, 1000, 1100, 2147483647]
        and any(.rules[];
            .priority == 900
            and .action == "deny(403)"
            and (.preview // false) == false
            and .match.expr.expression == $expression)
        ' "$OUT/p900-verificacion.json" \
        >/dev/null || return 1

    echo "P900 configurada correctamente: OK"
}

apply_refinement() {
    echo "Iniciando implementacion controlada..."

    if ! backup_policies; then
        echo "ERROR: no se completaron los respaldos."
        return 1
    fi

    if ! verify_pre_change_state; then
        echo "ERROR: configuracion previa no valida."
        return 1
    fi

    if ! create_xss_p900; then
        record_partial_failure
        return 1
    fi

    if ! verify_xss_p900; then
        record_partial_failure
        return 1
    fi

    if ! create_qa_p2000; then
        record_partial_failure
        return 1
    fi

    if ! verify_post_change_state; then
        record_partial_failure
        return 1
    fi

    echo "IMPLEMENTACION INICIAL COMPLETADA"
    echo "P1100 conservada hasta validacion QA."
    echo "P1000 conservada sin nuevas excepciones."
    echo "P2000 requiere limpieza posterior."
    echo "Evidencias: $OUT"
}

echo "6. Plan de refinamiento..."
echo "P900: Proteccion XSS"
echo "P1000: Conservar proteccion SQLi"
echo "P1100: Retirar solo tras validar P900"
echo "P2000: Autorizacion temporal QA"
echo "Default: DENY"
echo "Excepcion SQLi /comments: NO APLICADA"

if [[ "$MODE" == "--check" ]]; then
    echo "PREVALIDACION COMPLETADA"
    echo "No se modificaron recursos GCP."
    echo "Evidencias: $OUT"
    exit 0
fi

echo "Autorizacion declarada por el operador."
echo "IP QA confirmada por el operador: $QA_IP"

printf '%s\n' \
    "Proyecto: $PROJECT" \
    "Politica: $POLICY" \
    "IP QA: $QA_IP/32" \
    "Fecha UTC: $STAMP" \
    "Autorizacion: declarada por el operador" \
    > "$OUT/autorizacion-operador.txt"

apply_refinement
