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
