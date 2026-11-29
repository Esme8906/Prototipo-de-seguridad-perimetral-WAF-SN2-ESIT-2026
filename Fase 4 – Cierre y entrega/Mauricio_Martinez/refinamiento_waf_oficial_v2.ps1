# ==============================================================================
# SCRIPT DE REFINAMIENTO WAF - ENTORNO OFICIAL V2 (PROYECTO-7-WAF-SHIELD-CLOUD)
# Autor: Mauricio Martínez | Ejecución: David Guzmán | Validación QA: Edwin Gómez
# Objetivo: Resolver R-05 (falso positivo en POST /comments) y demostrar XSS
#           sin enmascaramiento por SQLi en la ruta de pruebas v2-test.
# ==============================================================================

$PROJECT = "proyecto-7-waf-shield-cloud"
$POLICY  = "waf-shield-policy-v2"

# 1. Prioridad 900: XSS ANTES que SQLi (Prioridad 1000) para evitar enmascaramiento
gcloud compute security-policies rules create 900 `
    --project=$PROJECT `
    --security-policy=$POLICY `
    --expression="evaluatePreconfiguredWaf('xss-v33-stable')" `
    --action=deny-403 `
    --description="Proteccion XSS OWASP CRS 3.3 (Prioridad 900 - antes de SQLi)"

# 2. Actualizar Prioridad 1000 (SQLi): Excluir /comments para eliminar falso positivo V-05/R-05
gcloud compute security-policies rules update 1000 `
    --project=$PROJECT `
    --security-policy=$POLICY `
    --expression="request.path != '/comments' && evaluatePreconfiguredWaf('sqli-v33-stable')" `
    --action=deny-403 `
    --description="Proteccion SQLi OWASP CRS 3.3 (Excluye /comments para evitar FP)"

# 3. Comando para que David / Edwin extraigan el log nativo de Cloud Logging tras la prueba:
# gcloud logging read 'resource.type="http_load_balancer" AND jsonPayload.enforcedSecurityPolicy.name="waf-shield-policy-v2"' --project=proyecto-7-waf-shield-cloud --limit=10 --format=json