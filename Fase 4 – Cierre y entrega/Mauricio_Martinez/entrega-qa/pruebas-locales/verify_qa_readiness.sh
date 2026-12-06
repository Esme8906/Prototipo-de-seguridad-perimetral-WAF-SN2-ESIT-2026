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
