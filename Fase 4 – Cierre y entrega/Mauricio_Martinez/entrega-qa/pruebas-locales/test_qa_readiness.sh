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
OUT="$(mktemp -d "$BASE/resultados-qa/simulacion-readiness-XXXXXX")"

source "$SCRIPT_DIR/verify_qa_readiness.sh"

# IP reservada para documentacion.
# No representa la IP real de Edwin.
QA_IP="192.0.2.10"

python3 - "$OUT" "$QA_IP" <<'PY'
import json
import sys
from pathlib import Path

out = Path(sys.argv[1])
ip = sys.argv[2]

xss = "evaluatePreconfiguredWaf('xss-v33-stable')"
sqli = "evaluatePreconfiguredWaf('sqli-v33-stable')"

def waf(priority, expression):
    return {
        "priority": priority,
        "action": "deny(403)",
        "preview": False,
        "match": {
            "expr": {"expression": expression}
        }
    }

policy = {
    "name": "waf-shield-policy-v2",
    "rules": [
        waf(900, xss),
        waf(1000, sqli),
        waf(1100, xss),
        {
            "priority": 2000,
            "action": "allow",
            "preview": False,
            "match": {
                "config": {"srcIpRanges": [ip + "/32"]}
            }
        },
        {
            "priority": 2147483647,
            "action": "deny(403)",
            "preview": False,
            "match": {
                "config": {"srcIpRanges": ["*"]}
            }
        }
    ]
}

(out / "politica-base.json").write_text(
    json.dumps(policy, indent=2)
)
PY

PASSED=0
FAILED=0

run_test() {
    local ID="$1"
    local EXPECTED="$2"
    local IP="$3"
    local FILTER="$4"
    local RC=0

    jq "$FILTER" "$OUT/politica-base.json" \
        > "$OUT/politica.json"

    cp "$OUT/politica.json" "$OUT/$ID-politica.json"

    verify_qa_readiness "$IP" \
        > "$OUT/$ID-output.txt" 2>&1 || RC=$?

    if [[ "$RC" == "$EXPECTED" ]]; then
        echo "$ID: TEST PASS"
        PASSED=$((PASSED + 1))
    else
        echo "$ID: TEST FAIL"
        FAILED=$((FAILED + 1))
    fi
}

run_test READY-01 0 "$QA_IP" '.'

run_test READY-02 1 "" '.'

run_test READY-03 1 "192.0.2.20" '.'

run_test READY-04 1 "$QA_IP" \
    '.rules |= map(select(.priority != 900))'

run_test READY-05 1 "$QA_IP" \
    '.rules[0].preview = true'

run_test READY-06 1 "$QA_IP" \
    '.rules[1].match.expr.expression = "false"'

run_test READY-07 1 "$QA_IP" \
    '.rules[3].match.config.srcIpRanges = ["*"]'

run_test READY-08 1 "$QA_IP" \
    '.rules[4].action = "allow"'

run_test READY-09 1 "$QA_IP" \
    '.name = "waf-shield-policy"'

echo "================================"
echo "Pruebas exitosas: $PASSED"
echo "Pruebas fallidas: $FAILED"
echo "Evidencias simuladas: $OUT"
echo "No se modificaron recursos GCP."

[[ "$FAILED" -eq 0 ]]
