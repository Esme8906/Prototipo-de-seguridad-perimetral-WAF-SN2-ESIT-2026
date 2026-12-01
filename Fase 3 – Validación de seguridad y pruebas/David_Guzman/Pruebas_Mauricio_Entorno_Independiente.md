# Pruebas complementarias de Mauricio — Fase 3

**Proyecto:** WAF Shield Cloud — SN-2 / ESIT  
**Responsable de esta revisión:** David Guzmán — Infraestructura  
**Corte técnico:** 29/11/2026 (El Salvador; 30/11 UTC).  
**Actualización documental:** 01/12/2026.

## 1. Alcance y fuentes

Revisión documental de `Fase 3 – Validación de seguridad y pruebas/Mauricio/README.md`, `comando gcloud.ps1`, en la copia `Prototipo-de-seguridad-perimetral-WAF-SN2-ESIT-2026-main(5).zip`. Se considera también la evaluación del tutor del 24/11/2026, apartado 8 (correcciones prioritarias). No se ejecutaron los scripts ni se consultó el sandbox en vivo.

El 01/12 se contrastaron nuevamente el README y el script de Mauricio en la copia `main(6).zip`; se mantienen los resultados históricos y la advertencia sobre precedencia.

El laboratorio local Nginx + ModSecurity y el sandbox `waf-shield-esit-sn2-2026` son independientes del proyecto oficial `proyecto-7-waf-shield-cloud`. No se desplegó la aplicación del sandbox en el entorno de David como parte de esta revisión. Los resultados siguientes son reportados por Mauricio, no pruebas nuevas de David.

## 2. Resultados históricos reportados

| Prueba | Local Nginx/ModSecurity | Sandbox Cloud Armor |
| --- | --- | --- |
| Healthcheck | HTTP 200 | HTTP 200 |
| Login legítimo | HTTP 200 | HTTP 200 |
| Dashboard | HTTP 200 | HTTP 200 |
| Credenciales inválidas | HTTP 401 | HTTP 401 |
| Control /admin | HTTP 403 | HTTP 403 |
| SQLi en login | HTTP 403 atribuido al WAF | HTTP 401 del backend; sin bloqueo WAF reportado |
| XSS en búsqueda | HTTP 403 atribuido al WAF | HTTP 200 del backend; sin bloqueo WAF reportado |
| Concurrencia (10 solicitudes) | 0 bloqueos WAF | 7 respuestas HTTP 429 atribuidas a rate limiting |

El README reporta 17 solicitudes por entorno y latencias medias de 85.81 ms (local) y 239.30 ms (sandbox). El tutor contrastó 17 registros JSON del sandbox. No se atribuye automáticamente el 403 de /admin al WAF: requiere evidencia de la capa que lo generó. La cifra de tres bloqueos WAF locales del README debe interpretarse con esa salvedad. No se extrapolan estos resultados a disponibilidad general ni a cobertura completa de ataques.

## 3. Diagnóstico de precedencia

El script histórico del sandbox define la política `waf-shield-sn2-policy`:

| Prioridad | Acción | Alcance |
| --- | --- | --- |
| 1000 | throttle; conform allow; exceed deny-429 | Todas las IP, 10 solicitudes/60 s/IP |
| 2000 | deny-403 | sqli-v33-stable |
| 3000 | deny-403 | xss-v33-stable |

La primera coincidencia de mayor prioridad puede hacer que throttle permita solicitudes dentro del umbral sin evaluar las reglas inferiores. Es una explicación técnica plausible de los resultados, no una causa confirmada mediante logs efectivos del sandbox. Revisar precedencia antes de modificar sensibilidad, tal como solicita el tutor. La evaluación señala sensibilidad predeterminada 4; no asumir que pasar a 2 o 3 aumenta la cobertura.

**No ejecutar `comando gcloud.ps1` en el proyecto oficial:** no fija explícitamente el proyecto en sus comandos y contiene creación y eliminación de recursos con nombres coincidentes con los oficiales (`waf-shield-backend`, `waf-shield-url-map`).

## 4. Contraste con el entorno oficial de David

| Aspecto | Oficial v1 | Oficial v2 |
| --- | --- | --- |
| Política | waf-shield-policy | waf-shield-policy-v2 |
| SQLi / XSS | 1000 / 1100 | 1000 / 1100 |
| Regla predeterminada | ALLOW | DENY 403 |
| V-05 | Falso positivo original; sin corrección aplicada | Reproducido y corregido mediante JSON Parsing STANDARD |
| Acceso temporal | No corresponde | Regla 2000 retirada mediante CHG-DG-06 |

El 24/11 se reprodujo V-05 en v2 (HTTP 403, firma 942260, E3-DG-58A/B), se habilitó JSON Parsing STANDARD (E3-DG-62) y se obtuvo HTTP 201 para el mismo comentario legítimo reconstruido (E3-DG-64A/B). Se conservaron bloqueos SQLi en URL y JSON (E3-DG-66A/B y 67A/B). XSS fue bloqueado en la muestra, pero por SQLi 1000 (E3-DG-68A/B y 69A/B); la coincidencia independiente de XSS 1100 queda pendiente. La política v1 coincide con su línea base (E3-DG-117). El cierre formal R-05 requiere coordinación con QA; no equivale a corregir v1.

## 5. Pendientes trasladados a Fase 4

La revisión detallada de las propuestas y scripts de refinamiento de Fase 4 se documentará por separado. No constituye una actividad ejecutada ni un resultado de Fase 3. Se mantiene pendiente la validación independiente de XSS y la coordinación formal de R-05.

## 6. Cierre FinOps y coordinación

Mauricio reporta desmantelamiento del sandbox y costo residual de $0.00/h. El script de eliminación no acredita ejecución ni facturación. Solicitar inventario final, comprobantes de eliminación y revisión de recursos residuales (incluidos almacenamiento, imágenes, IP y logs según corresponda). No afirmar costo auditado ni eliminación verificada sin esos comprobantes.

- Mauricio: revisar precedencia y aportar evidencia efectiva del sandbox; trasladar las propuestas de mejora a Fase 4.
- Edwin: validar R-05 formalmente con solicitudes, resultados y logs correlacionados; priorizar casos QA pendientes.
- David: conservar aislamiento v1/v2 y aplicar únicamente cambios autorizados en el entorno oficial.
- Liderazgo: conciliar tablero y entregables sin marcar como completadas pruebas no ejecutadas.

## 7. Estado de cierre

Revisión documental completada. Diagnóstico del sandbox, inventario FinOps, cierre formal R-05 y validación independiente XSS pendientes según su responsable. No se realizaron cambios en GCP ni en archivos de Mauricio. Las referencias E3-DG corresponden al registro de David; la presencia de los archivos nuevos en GitHub deberá verificarse durante la publicación.

## Conciliación documental — 01/12/2026

Se verificaron los tres archivos históricos mediante SHA256 y se recuperó su contenido en Cloud Shell. Las capturas complementarias no sustituyen la fecha ni la captura original.

| Referencia histórica | Evidencia complementaria |
|---|---|
| E3-DG-52 | [E3-DG-119](Evidencias/E3-DG-119_Recuperacion_Documental_Firma_SQLi_942260_V05.png) |
| E3-DG-61 | [E3-DG-120](Evidencias/E3-DG-120_Recuperacion_Documental_Respaldo_Pre_CHG-DG-02.png) |
| E3-DG-82 | [E3-DG-121](Evidencias/E3-DG-121_Recuperacion_Documental_Evento_ACCEPT_Post_CHG-DG-03.png) |
| Integridad de los tres archivos | [E3-DG-118](Evidencias/E3-DG-118_Verificacion_Integridad_Archivos_Recuperados.png) |

El paquete privado contiene 164 imágenes y un índice provisional. Las cuatro referencias complementarias son destinos previstos de publicación y no aparecen en el ZIP original main(6). La revisión visual de privacidad queda pospuesta; publicación definitiva, índice, bitácora y Kanban siguen pendientes. No se declara cierre formal R-05 ni validación independiente XSS.

## 8. Continuidad hacia Fase 4 — criterios de integración

La infraestructura oficial de Fase 2 y el cierre técnico individual de Fase 3 constituyen la línea base. El sandbox de Mauricio aporta resultados comparativos, no una certificación del entorno oficial ni autorización para reutilizar sus scripts.

| Actividad | Responsable propuesto | Criterio de aceptación |
|---|---|---|
| Precedencia y rate limiting | Mauricio / David | Revisar el orden de evaluación; comprobar que el control volumétrico no omita la inspección SQLi/XSS. No trasladar automáticamente el umbral del sandbox. |
| XSS independiente | David / Edwin | Evento DENY atribuible a la regla XSS; regresión SQLi y tráfico legítimo. |
| V05 / R-05 | Edwin / David | Repetir comentario legítimo y conciliar cierre formal de QA. |
| Integración de aplicación | Jhony / David | Confirmar commit exacto y digest del artefacto; conservar la correspondencia histórica de nueve archivos. |
| Entorno final | David | Servicio, NEG, backend y política independientes; validar DNS, TLS, ingreso y rutas sin alterar v1/v2. |
| FinOps | Mauricio / David | Inventarios separados, evidencia de eliminación del sandbox y costos del entorno oficial. |

La propuesta oficial contempla XSS 900, SQLi 1000, JSON Parsing STANDARD y regla predeterminada ALLOW. Es una hipótesis de diseño sujeta a autorización y regresión, no una configuración ejecutada. ALLOW no garantiza acceso exclusivo del equipo; el hostname tampoco aísla por sí solo las rutas del balanceador compartido. El rate limiting del sandbox no forma parte de la configuración final propuesta actualmente.

CHG-F4-DG-01 permanece pendiente de autorización. Las nuevas ejecuciones se registrarán con evidencias E4-DG, sin modificar los resultados históricos de Mauricio ni David. No se ejecutaron comandos ni se modificaron recursos durante esta actualización.

Documentos relacionados: [README](README.md), [Matriz de pruebas](Matriz_Pruebas.md), [Análisis WAF](Analisis_Reglas_WAF.md), [Registro Cloud Logging](Registro_Cloud_Logging.md).


## Complemento documental — 01/12/2026

### Control presupuestario (FinOps)

Al 01/12/2026, Google Cloud Billing Reports muestra $276.00 USD disponibles de $300.00 USD iniciales. El consumo acumulado es $24.00 USD (8%); queda el 92%. David confirma que WAF Shield Cloud es el único proyecto de la cuenta. El costo neto mostrado para el 1 de diciembre es $0.00, con beneficios aplicados; esto no implica infraestructura gratuita. La disponibilidad futura depende de la vigencia de los créditos. El desglose por servicio, vencimiento y proyección operativa quedan para Fase 4. Evidencia E3-DG-122, publicada según confirmación del estudiante el 01/12; no verificada independientemente en GitHub.

[E3-DG-122](Evidencias/E3-DG-122_Control_Presupuestario_GCP.png)

Inventario de archivos: [Índice de evidencias](Indice_Evidencias.md). La sanitización permanece pospuesta.
