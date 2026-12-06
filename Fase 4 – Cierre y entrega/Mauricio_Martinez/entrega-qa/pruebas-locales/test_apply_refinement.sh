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
OUT="$(mktemp -d "$BASE/resultados-qa/simulacion-apply-XXXXXX")"

source "$SCRIPT_DIR/apply_refinement.sh"

PASSED=0
FAILED=0

mock_step() {
    local STEP="$1"

    printf '%s\n' "$STEP" >> "$TRACE"

    [[ "$STEP" != "$FAIL_STEP" ]]
}

backup_policies() {
    mock_step backup
}

verify_pre_change_state() {
    mock_step precheck
}

create_xss_p900() {
    mock_step p900
}

verify_xss_p900() {
    mock_step verify900
}

create_qa_p2000() {
    mock_step p2000
}

verify_post_change_state() {
    mock_step postcheck
}

record_partial_failure() {
    printf '%s\n' recovery >> "$TRACE"
}

run_test() {
    local ID="$1"
    local FAIL_STEP="$2"
    local EXPECTED_RC="$3"
    local EXPECTED_TRACE="$4"
    local TRACE="$OUT/$ID-trace.txt"
    local RC=0
    local ACTUAL_TRACE

    : > "$TRACE"

    apply_refinement > "$OUT/$ID-output.txt" 2>&1 || RC=$?

    ACTUAL_TRACE="$(paste -sd ',' "$TRACE")"

    if [[ "$RC" == "$EXPECTED_RC" &&
          "$ACTUAL_TRACE" == "$EXPECTED_TRACE" ]]; then

        echo "$ID: TEST PASS"
        PASSED=$((PASSED + 1))

    else

        echo "$ID: TEST FAIL"
        echo "Esperado: $EXPECTED_TRACE"
        echo "Obtenido: $ACTUAL_TRACE"
        FAILED=$((FAILED + 1))

    fi
}

run_test APPLY-01 none 0 \
    "backup,precheck,p900,verify900,p2000,postcheck"

run_test APPLY-02 backup 1 \
    "backup"

run_test APPLY-03 precheck 1 \
    "backup,precheck"

run_test APPLY-04 p900 1 \
    "backup,precheck,p900,recovery"

run_test APPLY-05 p2000 1 \
    "backup,precheck,p900,verify900,p2000,recovery"

run_test APPLY-06 postcheck 1 \
    "backup,precheck,p900,verify900,p2000,postcheck,recovery"

run_test APPLY-07 verify900 1     "backup,precheck,p900,verify900,recovery"

echo "================================"
echo "Pruebas exitosas: $PASSED"
echo "Pruebas fallidas: $FAILED"
echo "Evidencias simuladas: $OUT"
echo "No se modificaron recursos GCP."

[[ "$FAILED" -eq 0 ]]
