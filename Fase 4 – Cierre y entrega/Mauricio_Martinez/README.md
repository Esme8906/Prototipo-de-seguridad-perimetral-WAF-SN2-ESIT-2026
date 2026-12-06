# Bitácora Técnica — Fase 4: Cierre, Refinamiento QA y Subsanación de Observaciones

- **Responsable:** Mauricio Martínez (`@Mauricio-coder783`)
- **Entorno Oficial:** `proyecto-7-waf-shield-cloud` (`waf-shield-policy-v2`)
- **Entorno Sandbox Aislado:** `waf-shield-esit-sn2-2026`
- **Fecha de cierre:** 6 de diciembre de 2026

---

## 1. Cierre de Hallazgo R-05 en Entorno Oficial (`proyecto-7-waf-shield-cloud`)
Se ejecutó el ajuste quirúrgico sobre la regla de prioridad `P1000` (`evaluatePreconfiguredWaf('sqli-v33-stable')`) en `waf-shield-policy-v2`, incorporando `opt_out_rule_ids` para las cuatro firmas generadoras de falsos positivos en `POST /comments`:
- `owasp-crs-v030301-id942260-sqli`
- `owasp-crs-v030301-id942340-sqli`
- `owasp-crs-v030301-id942431-sqli`
- `owasp-crs-v030301-id942432-sqli` (detectada en Cloud Logging a las `2026-12-05T18:31:16Z`).

### Resultados de Validación QA (`35.254.100.4`)
- **Flujo legítimo (`POST /comments` con signos de puntuación):** `HTTP/2 201` (permitido por `P2050` a las `19:50:43Z`).
- **Regresión SQLi clásica (`' OR '1'='1`):** `HTTP/2 403` (bloqueado por `P1000`, firma activa `942180` a las `19:47:39Z`).
- **Caso borde (`O'Connor` + `;` + `--`):** `HTTP/2 403` (bloqueado por firma `942440` a las `19:46:36Z`; se mantiene activa como riesgo aceptado para impedir inyecciones basadas en comilla simple y comentarios SQL).

---

## 2. Subsanación Técnica de Observaciones de Fase 3 (Entorno Sandbox)
1. **Precedencia de `throttle` vs. firmas OWASP CRS:** En Cloud Armor las reglas se evalúan en orden ascendente de prioridad numérica. Al ubicar `throttle` en `P1000` antes de SQLi (`P2000`) y XSS (`P3000`), toda petición que excede el umbral recibe `HTTP 429` antes de alcanzar la inspección de firmas de capa 7. Al reordenar (`SQLi` en `P1000`, `XSS` en `P1100` y `throttle` en `P2000`), las cargas maliciosas se bloquean primero con `HTTP 403` independientemente del contador de tasa.
2. **Ventana de *rate limiting* (60 s) vs. pausas de prueba (10 s):** La regla `throttle` opera sobre una ventana móvil de 60 segundos (`interval-sec=60`). Introducir pausas de 10 s entre ráfagas reduce la frecuencia efectiva por minuto por debajo de `rate-limit-threshold-count`, evitando disparar `429` sin que ello implique fallo de sensibilidad del WAF.
3. **Respaldo en logs nativos y corrección de diagnóstico:** Se descarta atribuir bloqueos o permisos a la sensibilidad predeterminada sin evidencia; toda validación se respalda mediante los campos nativos `jsonPayload.enforcedSecurityPolicy.priority`, `configuredAction`, `outcome` y `preconfiguredExprIds` en `evidencias/logs_nativos_sandbox.yaml`.
4. **Aislamiento, Scripts Separados y Control FinOps:** Todos los comandos fijan explícitamente `--project="waf-shield-esit-sn2-2026"`. Creación (`01_crear_sandbox.sh`) y destrucción (`02_limpiar_sandbox.sh`) operan en scripts independientes. Tras las pruebas se verificó inventario vacío (`0` instancias, `0` políticas, `0` forwarding rules y `0` IPs estáticas) en `evidencias/comprobante_eliminacion_inventario.txt`.
