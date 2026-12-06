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
