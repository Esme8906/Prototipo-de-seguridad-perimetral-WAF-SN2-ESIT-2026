# Análisis de reglas WAF y falsos positivos — Fase 3

**Proyecto:** WAF Shield Cloud — Equipo SN-2  
**Responsable:** [@trabajodavidg](https://github.com/trabajodavidg)  
**Fecha del análisis:** 12 de noviembre de 2026  
**Fecha límite de Kanban:** 19 de noviembre de 2026  
**Política original:** `waf-shield-policy`  
**Actualización de cierre:** 29/11/2026 (hora de El Salvador; eventos hasta 30/11 UTC)  
**Conciliación documental:** 01/12/2026  
**Política experimental:** `waf-shield-policy-v2`

## 1. Objetivo

Comparar los resultados del tráfico legítimo y sospechoso, identificar bloqueos inesperados o solicitudes sospechosas permitidas, y determinar con evidencia si corresponde modificar las reglas de Cloud Armor.

## 2. Configuración observada

| Prioridad | Expresión | Acción | Estado de evaluación |
|---|---|---|---|
| 1000 | `evaluatePreconfiguredWaf('sqli-v33-stable')` | `deny(403)` | `preview: false` |
| 1100 | `evaluatePreconfiguredWaf('xss-v33-stable')` | `deny(403)` | `preview: false` |
| 2147483647 | Regla predeterminada | `allow` | `preview: false` |

**Fuente:** [E3-DG-03 — Configuración de reglas](Evidencias/E3-DG-03_Reglas_Cloud_Armor.png).

## 3. Comparación de resultados

Según la [matriz de ocho pruebas](Matriz_Pruebas.md):

- **Tráfico legítimo:** 4 de 4 casos recibieron HTTP 200, incluido `O'Reilly`, una entrada con apóstrofo. **No se observó un falso positivo en estos casos.**
- **Tráfico sospechoso:** 4 de 4 casos recibieron HTTP 403 (un SQLi y tres variantes XSS). **No se observó una solicitud sospechosa permitida en esta muestra.**
- Los resultados observados coincidieron con los esperados, pero la muestra es limitada y no prueba la ausencia general de falsos positivos o falsos negativos.

## 4. Hallazgo: coincidencias SQLi en solicitudes XSS

| Caso | Evidencia de solicitud | Evidencia de registro | Regla aplicada | Firma registrada |
|---|---|---|---|---|
| F3-DG-05 — SQLi | [E3-DG-09](Evidencias/E3-DG-09_Prueba_SQL_Injection.png) | [E3-DG-12](Evidencias/E3-DG-12_Consulta_Eventos_WAF.png) | Prioridad 1000 | `owasp-crs-v030301-id942180-sqli` (registro 16:12:25) |
| F3-DG-06 — XSS `script` | [E3-DG-10](Evidencias/E3-DG-10_Prueba_XSS.png) | [E3-DG-12](Evidencias/E3-DG-12_Consulta_Eventos_WAF.png) | Prioridad 1000 | `owasp-crs-v030301-id942431-sqli` |
| F3-DG-07 — XSS `img` | [E3-DG-13](Evidencias/E3-DG-13_Validacion_Adicional_XSS.png) | [E3-DG-14](Evidencias/E3-DG-14_Correlacion_XSS_Cloud_Armor.png) | Prioridad 1000 | `owasp-crs-v030301-id942431-sqli` |
| F3-DG-08 — XSS `svg` | [E3-DG-16](Evidencias/E3-DG-16_Prueba_Adicional_XSS_SVG.png) | [E3-DG-17](Evidencias/E3-DG-17_Correlacion_XSS_SVG_Cloud_Armor.png) | Prioridad 1000 | `owasp-crs-v030301-id942432-sqli` |

Los registros incluyen `enforcedSecurityPolicy.name: waf-shield-policy`, `configuredAction: DENY`, `outcome: DENY` y `statusDetails: denied_by_security_policy`. La correlación se apoya en las marcas de tiempo, las rutas y los parámetros codificados de las solicitudes.

**Interpretación:** la regla SQLi de prioridad 1000 coincidió con las tres cargas XSS evaluadas y produjo el rechazo. Esto no demuestra que la regla XSS de prioridad 1100 esté defectuosa; tampoco demuestra que esa regla haya bloqueado independientemente una solicitud.

La búsqueda de eventos `enforcedSecurityPolicy.priority=1100` del 12/11/2026 no devolvió resultados ([E3-DG-15](Evidencias/E3-DG-15_Busqueda_Eventos_Regla_XSS.png)). La ausencia de registros coincidentes **no equivale** a prueba de mal funcionamiento.

## 5. Decisión sobre ajustes

**Decisión al 12/11/2026: no modificar reglas.**

**Justificación:** todos los casos ejecutados produjeron el código esperado; no se observó un falso positivo en los cuatro casos legítimos ni una solicitud sospechosa permitida en los cuatro casos sospechosos. Los eventos recuperados confirman que Cloud Armor ejecutó las denegaciones documentadas.

**Cambios realizados al 12/11 en v1:** ninguno.  
**Pruebas posteriores a cambios:** no aplican, porque no se modificó la política.

Esta decisión es **acotada a los casos probados**. La prioridad 1100 permanece sin validación independiente y debe documentarse como limitación, no como falla confirmada.

## 6. Seguimiento recomendado

1. Ampliar la matriz con entradas legítimas representativas para mejorar la detección de falsos positivos.
2. Diseñar una validación controlada de la regla XSS que permita observar su actuación sin debilitar la protección del entorno; documentar cualquier cambio **antes** de aplicarlo y repetir los casos afectados.
3. Conservar registros con marcas UTC, URL, política, prioridad, firma y acción.
4. Si se identifica un bloqueo legítimo o un ataque permitido, abrir un análisis específico y justificar cualquier ajuste antes de ejecutarlo.

## 7. Estado de la tarjeta Kanban

**Análisis técnico:** completado el 12/11/2026.  
**Ajustes al 12/11:** no necesarios según los casos evaluados; ninguno realizado en v1. Véanse las actualizaciones posteriores de v2.

---

## Actualización complementaria — 22 de noviembre de 2026

### Política aislada de pruebas v2

| Prioridad | Condición | Acción | Preview |
|---|---|---|---|
| 1000 | `evaluatePreconfiguredWaf('sqli-v33-stable')` | `deny(403)` | `false` |
| 1100 | `evaluatePreconfiguredWaf('xss-v33-stable')` | `deny(403)` | `false` |
| 2000 | IP temporal inicial (valor omitido en versión pública) | `allow` | `false` |
| 2147483647 | Todas las demás IP (`*`) | `deny(403)` | `false` |

Las solicitudes con cargas XSS probadas en v2 produjeron HTTP 403, pero los eventos correlacionados correspondieron a **SQLi prioridad 1000** (firma `owasp-crs-v030301-id942431-sqli`), no a XSS 1100. Por tanto, no afirmar que se haya probado el bloqueo independiente por XSS. No se modificaron las expresiones SQLi/XSS durante esta actualización. La regla temporal de acceso tuvo cambios de IP; véase el registro posterior.

**Distinción:** el análisis original del 12/11 describe `waf-shield-policy` de producción, cuya regla predeterminada era `allow`. Esta sección describe exclusivamente `waf-shield-policy-v2` y su regla predeterminada `deny(403)`; no fusionar ambas configuraciones.


---

## 8. Recuperación y refinamiento — 24 de noviembre de 2026

La decisión histórica de no ajustar reglas queda limitada a la muestra original. El caso V-05 de QA motivó un nuevo análisis. No se modificó la política de producción v1.

| Etapa | Resultado | Evidencia |
|---|---|---|
| Evento original de Edwin, 19/11, POST /comments en v1 | HTTP 403; prioridad 1000; `owasp-crs-v030301-id942260-sqli`; `body_denied_by_security_policy` | E3-DG-52–53 |
| Reproducción controlada en v2, 24/11 22:17:57 UTC | HTTP 403; misma firma 942260 y prioridad 1000 | E3-DG-58A/B–59 |
| Respaldo previo y configuración | Sin JSON Parsing STANDARD explícito | E3-DG-60–61 |
| CHG-DG-02 autorizado | `advancedOptionsConfig.jsonParsing: STANDARD`; reglas sin cambios | E3-DG-62, 75 |
| Revalidación, 24/11 22:35:02 UTC | HTTP 201; ACCEPT prioridad 2000 | E3-DG-64A/B–65 |

Texto legítimo reconstruido: «Solicito información sobre Ingeniería Informática». La solicitud original exacta (serialización, Content-Type y fragmento coincidente) no está disponible. La reproducción empleó JSON. La coincidencia de firma y el resultado posterior sustentan el refinamiento para este caso, no una eliminación general de falsos positivos. No se excluyó `/comments` ni se deshabilitó SQLi. STANDARD afecta el procesamiento de solicitudes JSON de la política v2; requiere regresión.

### Regresión posterior al refinamiento

| Caso | HTTP | Regla / resultado | Evidencia |
|---|---|---|---|
| Healthcheck legítimo | 200 | ACCEPT 2000 | E3-DG-63A/B |
| Comentario legítimo | 201 | ACCEPT 2000 | E3-DG-64A/B |
| SQLi en URL | 403 | DENY 1000, 942390 | E3-DG-66A/B |
| SQLi en JSON | 403 | DENY 1000, 942390 | E3-DG-67A/B |
| XSS en URL | 403 | DENY 1000, 942431 | E3-DG-68A/B |
| XSS en JSON | 403 | DENY 1000, 942431 | E3-DG-69A/B |
| XSS independiente | No demostrado | Prioridad 1100 sin evento atribuible | E3-DG-70–72 |
| IP no autorizada, 29/11 local | 403 | DENY 2147483647 | E3-DG-77A/B–78 |
| Integridad v1 | Sin diferencias | SHA256 idéntico | E3-DG-74, 117 |

El recuento del plan de regresión es 9/10 criterios aprobados (incluye la correlación del comentario legítimo como criterio separado). No equivale a cobertura universal. Los cuatro eventos de cargas sospechosas se consolidaron en E3-DG-73.

## 9. Registro de cambios autorizados (v2)

| Cambio | Fecha local | Alcance | Evidencia |
|---|---|---|---|
| CHG-DG-01 | 24/11 | Actualizar IP temporal de regla 2000 | E3-DG-54–57 |
| CHG-DG-02 | 24/11 | Activar JSON Parsing STANDARD | E3-DG-60–65, 75 |
| CHG-DG-03 | 29/11 | Actualizar IP temporal de regla 2000 | E3-DG-79–82 |
| CHG-DG-04 | 29/11 | Actualizar IP temporal de regla 2000 | E3-DG-90–94 |
| CHG-DG-05 | 29/11 | Agregar IP temporal del navegador conservando Cloud Shell | E3-DG-104–106 |
| CHG-DG-06 | 29/11 | Eliminar regla 2000 y ambas autorizaciones | E3-DG-112–115B |

Los cambios de IP son controles operativos de acceso, no refinamientos de falsos positivos. Los respaldos YAML son documentales; no se probó su restauración. Los valores de IP de clientes se omiten en esta versión pública.

## 10. Configuración final y retiro de accesos

| Prioridad | Condición | Acción | Preview |
|---|---|---|---|
| 1000 | `evaluatePreconfiguredWaf('sqli-v33-stable')` | `deny(403)` | false |
| 1100 | `evaluatePreconfiguredWaf('xss-v33-stable')` | `deny(403)` | false |
| 2147483647 | `*` | `deny(403)` | false |

JSON Parsing: STANDARD. Fingerprint final observado: `3FTnKZztZ5c=`. Regla 2000 eliminada (E3-DG-113).

| Evento (30/11 UTC) | HTTP | Resultado | Evidencia |
|---|---|---|---|
| 04:39:07, Cloud Shell | 200 | ACCEPT 2000 anterior | E3-DG-114A/B-DIAG |
| 04:47:14, Cloud Shell | 403 | DENY 2147483647 | E3-DG-114A/B |
| 04:50:11, Chrome | 403 | DENY 2147483647 | E3-DG-115A/B |

H-DG-72: comportamiento consistente con propagación transitoria, sin causa exacta confirmada. Entre las solicitudes de Cloud Shell transcurrieron 8 min 7 s; no es una medición exacta de propagación. El retiro efectivo quedó demostrado para ambos orígenes. El archivo hosts de Windows se restauró y verificó por SHA256; se limpió la caché DNS (E3-DG-116A/B/C).

La política v1 final y su línea base del 24/11 tienen SHA256 idéntico `11b53d58d4b81485b45288de68b517981d8c19c25128490bdc583eca49d648e1`, sin diferencias mediante diff (E3-DG-117). Esto acredita integridad de la política, no de todos los recursos de producción.

## 11. Decisión final y seguimiento

- Refinamiento V-05 demostrado en v2; no afirmar corrección en v1 ni cierre formal de R-05 de QA sin confirmación de Edwin.
- Mantener SQLi en todas las rutas, incluido `/comments`. No ejecutar scripts propuestos que excluyan esa ruta. Evaluar precedencia XSS 900 en Fase 4 con autorización, respaldo, regresión y rollback; no se aplicó en Fase 3.
- La regla XSS 1100 no tiene validación independiente; los bloqueos XSS observados corresponden a SQLi 1000.
- v2 queda sin autorización externa legítima. Definir acceso controlado para QA antes de la siguiente fase; no crear recursos ni abrir acceso sin autorización.
- Distinguir HTTP 403 de `/admin` generado por la aplicación (ACCEPT 2000, E3-DG-100A/B) del rechazo perimetral SQLi observado en Chrome (DENY 1000, E3-DG-110A/B/C).
- Mantener documentados certificado autofirmado, costos potenciales de logging al 100%, trazabilidad pendiente del commit exacto de Jhony y alcance limitado de las pruebas.

**Estado propuesto para Kanban:** cierre técnico del análisis y refinamiento individual al 29/11/2026, con limitaciones explícitas; publicación documental y cierre formal de QA pendientes de verificación. No marcar la validación independiente XSS como Done.

**Documentos relacionados:** [Matriz de pruebas](Matriz_Pruebas.md), [Registro Cloud Logging](Registro_Cloud_Logging.md), [README](README.md). Los identificadores de evidencia nuevos corresponden al registro de ejecución; sus archivos y enlaces definitivos deberán verificarse al publicar. Las referencias históricas se conservan del documento original.

## Conciliación documental — 01/12/2026

Se verificaron los tres archivos históricos mediante SHA256 y se recuperó su contenido en Cloud Shell. Las capturas complementarias no sustituyen la fecha ni la captura original.

| Referencia histórica | Evidencia complementaria |
|---|---|
| E3-DG-52 | [E3-DG-119](Evidencias/E3-DG-119_Recuperacion_Documental_Firma_SQLi_942260_V05.png) |
| E3-DG-61 | [E3-DG-120](Evidencias/E3-DG-120_Recuperacion_Documental_Respaldo_Pre_CHG-DG-02.png) |
| E3-DG-82 | [E3-DG-121](Evidencias/E3-DG-121_Recuperacion_Documental_Evento_ACCEPT_Post_CHG-DG-03.png) |
| Integridad de los tres archivos | [E3-DG-118](Evidencias/E3-DG-118_Verificacion_Integridad_Archivos_Recuperados.png) |

El ZIP original main(6) contiene 206 rutas PNG (160 contenidos únicos por SHA256). El paquete privado consolidado contiene 164 imágenes, incluidas las cuatro complementarias. E3-DG-118–121 aún no figuran en el ZIP original; sus enlaces son destinos previstos de publicación. La sanitización queda pospuesta; la publicación, el índice definitivo, la bitácora y Kanban siguen pendientes. No se declara cierre formal R-05 ni validación independiente XSS.

## 12. Continuidad hacia Fase 4 — propuesta sujeta a autorización

La infraestructura de Fase 2 y los resultados de Fase 3 constituyen la línea base. No se modificará v1 ni se reabrirá v2 sin autorización.

| Parámetro | v1 histórica | v2 al cierre | Entorno final propuesto |
|---|---|---|---|
| SQLi | 1000 DENY 403 | 1000 DENY 403 | 1000 DENY 403 |
| XSS | 1100 DENY 403 | 1100 DENY 403 | 900 DENY 403 |
| Regla predeterminada | ALLOW | DENY 403 | ALLOW |
| JSON Parsing STANDARD | No confirmado | Habilitado | Propuesto |
| Regla temporal 2000 | No aplica | Eliminada | No prevista |

La precedencia XSS 900 es una hipótesis de diseño, no un resultado demostrado. El cambio de precedencia puede modificar la atribución de bloqueos y requiere validar tanto XSS como SQLi y tráfico legítimo. La regla predeterminada ALLOW permitiría acceso público al tráfico no bloqueado; no equivale a acceso exclusivo del equipo. El hostname por sí solo no constituye aislamiento, especialmente con la ruta predeterminada v1 del balanceador compartido.

| Actividad | Criterio de aceptación |
|---|---|
| XSS independiente | Evento DENY atribuible a XSS; regresión SQLi y tráfico legítimo |
| V05 / R-05 | Repetir comentario legítimo y conciliar cierre formal con Edwin |
| Integración | Confirmar commit exacto de Jhony y digest del artefacto |
| Infraestructura | Servicio, NEG, backend y política final independientes; verificar rutas e ingreso restringido |
| Acceso estable | Verificar IP reservada, DNS, TLS confiable y alcance de acceso autorizado |
| Operación | Registrar costos, logging, respaldo y procedimiento de rollback; verificar resultados |

El inventario inicial de Fase 4 registró la IP reservada `34.160.56.213` y la resolución DNS de `final.34.160.56.213.sslip.io`. El hostname no está validado como acceso operativo. El certificado existente vence el 06/12/2026 (hora local). Se propone reutilizar el artefacto v2 validado en `waf-shield-app-final`, con `waf-shield-policy-final`, `waf-shield-neg-final` y `waf-shield-backend-final`. CHG-F4-DG-01 sigue pendiente de autorización; no se ha creado el servicio final. Los cambios nuevos se documentarán con evidencias E4-DG, sin alterar los resultados de Fase 3.

**Estado:** cierre técnico individual al 29/11; recuperación documental al 01/12; publicación y validaciones pendientes según [README](README.md) y [Matriz de pruebas](Matriz_Pruebas.md).


## Complemento documental — 01/12/2026

La línea base financiera de Fase 4 es de $276.00 USD en créditos disponibles; véase [README](README.md) y [E3-DG-122](Evidencias/E3-DG-122_Control_Presupuestario_GCP.png). No constituye una prueba técnica adicional.

Inventario de archivos: [Índice de evidencias](Indice_Evidencias.md). La sanitización permanece pospuesta.
