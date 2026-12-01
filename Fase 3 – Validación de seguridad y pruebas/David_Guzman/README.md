# David Guzmán — Fase 3: Validación de seguridad y pruebas

**Proyecto:** WAF Shield Cloud – Seguridad Perimetral para Aplicaciones en la Nube  
**Equipo:** SN-2 / ESIT  
**Responsable:** [David Guzmán (@trabajodavidg)](https://github.com/trabajodavidg)  
**Tutor:** Ing. Carlos Guillermo Rodríguez  
**Corte técnico:** 29/11/2026, hora de El Salvador (30/11/2026 UTC).  
**Conciliación documental:** 01/12/2026.  
**Fecha límite original de tarjetas Kanban:** 19/11/2026.

## 1. Propósito y alcance

Documentar las pruebas de tráfico legítimo y sospechoso, análisis y refinamiento del WAF, correlación de eventos en Cloud Logging e integración del aplicativo. Se conservan los resultados históricos del 12 y 22 de noviembre y se incorporan las verificaciones de recuperación del 24 y 29 de noviembre. Los resultados se limitan a los escenarios ejecutados; no constituyen una auditoría exhaustiva.

## 2. Entorno y arquitectura

Proyecto GCP `proyecto-7-waf-shield-cloud`, región `us-central1`, servicio Cloud Run `waf-shield-app`. Balanceador HTTPS `34.160.56.213`, URL Map `waf-shield-url-map`, ingreso Cloud Run `internal-and-cloud-load-balancing`.

| Componente | Producción v1 | Experimental v2 |
|---|---|---|
| Revisión | `waf-shield-app-00001-xpf` | `waf-shield-app-00002-vxt` |
| Tráfico directo del servicio | 100 % | Sin porcentaje asignado; tag `v2-test` |
| Ruta del balanceador | Predeterminada | `v2-test.waf-shield.test` |
| Backend | `waf-shield-backend` | `waf-shield-backend-v2` |
| NEG | `waf-shield-neg` | `waf-shield-neg-v2` |
| Política | `waf-shield-policy` | `waf-shield-policy-v2` |
| SQLi / XSS | DENY 1000 / 1100 | DENY 1000 / 1100 |
| Regla predeterminada | ALLOW | DENY 403 |
| Logging | Habilitado, muestra 100 % | Habilitado, muestra 100 % |

La tabla refleja las últimas verificaciones documentadas, no una consulta nueva. El hostname `.test` requiere resolución controlada; el certificado es autofirmado y `curl -k` se utilizó exclusivamente en laboratorio. No se acredita TLS de confianza pública.

## 3. Tarea 1 — Pruebas de tráfico

El 12/11 se obtuvieron 8/8 resultados esperados: cuatro solicitudes legítimas HTTP 200 (healthcheck, portal y dos búsquedas) y cuatro sospechosas HTTP 403 (SQLi y tres variantes XSS). Los casos, horas UTC y evidencias se conservan en la [matriz de pruebas](Matriz_Pruebas.md). El 22/11 se verificaron la ruta v2, sus componentes y eventos ACCEPT 2000 y DENY 1000. Las muestras XSS bloqueadas no acreditan la regla XSS 1100 de manera independiente.

## 4. Tarea 2 — Análisis y refinamiento

La decisión inicial de no ajustar reglas era válida únicamente para la muestra del 12/11. Posteriormente, el caso V-05 de Edwin mostró un comentario legítimo bloqueado en v1 por SQLi 1000, firma 942260. El 24/11 se reprodujo en v2 mediante un cuerpo JSON reconstruido a partir del texto documentado. El cuerpo original exacto no está disponible.

CHG-DG-02 habilitó `jsonParsing: STANDARD` en v2 sin desactivar SQLi ni excluir `/comments`. La repetición del comentario pasó de HTTP 403 a HTTP 201, con ACCEPT 2000. La corrección se demostró exclusivamente en v2; no se modificó la política v1.

Regresión: **9/10 criterios aprobados**. SQLi en URL y JSON continuó bloqueado; las muestras XSS también fueron bloqueadas, pero por SQLi 1000 (firma 942431). La atribución independiente a XSS 1100 queda pendiente. Véase [Análisis de reglas WAF](Analisis_Reglas_WAF.md).

### Registro de cambios autorizados

| Cambio | Fecha local | Alcance |
|---|---|---|
| CHG-DG-01 | 24/11 | Actualización IP temporal de Cloud Shell, regla 2000 v2 |
| CHG-DG-02 | 24/11 | JSON Parsing STANDARD en v2 |
| CHG-DG-03 | 29/11 | Actualización IP temporal, regla 2000 v2 |
| CHG-DG-04 | 29/11 | Actualización IP temporal, regla 2000 v2 |
| CHG-DG-05 | 29/11 | Adición temporal del navegador, conservando Cloud Shell |
| CHG-DG-06 | 29/11 | Eliminación de regla 2000 y retiro de ambos accesos |

## 5. Tarea 3 — Cloud Logging e integración

Se correlacionaron solicitudes por fecha UTC, URL, estado HTTP, backend, política, prioridad, acción y trazas cuando estaban disponibles. Los eventos de `/admin` HTTP 403 corresponden a la aplicación (WAF ACCEPT 2000), no a un bloqueo perimetral. Véase [Registro Cloud Logging](Registro_Cloud_Logging.md).

Se verificó la procedencia del artefacto v2 mediante Cloud Build, Artifact Registry, archivo fuente y revisión Cloud Run. Nueve archivos comunes con la entrega ZIP de Jhony coincidieron por SHA256; falta identificar el commit exacto. El HTML servido coincidió con el archivo fuente por SHA256. Se validaron login válido e inválido, dashboard con y sin token, búsqueda legítima, comentario legítimo y restricción de administración. Desde Chrome se comprobó el manejo de HTTP 403 por el frontend y su atribución a Cloud Armor. El acceso directo probado a la URL etiquetada de Cloud Run devolvió HTTP 404; no se afirma prevención universal de bypass.

## 6. Estado final de seguridad

CHG-DG-06 retiró la regla 2000 de v2. Permanecen SQLi 1000, XSS 1100 y default DENY 2147483647, con JSON Parsing STANDARD. El primer intento posterior aún obtuvo HTTP 200 por la regla anterior; el reintento 8 min 7 s después obtuvo HTTP 403 por default DENY. El intervalo no mide exactamente la propagación. Chrome también obtuvo HTTP 403 por default DENY. El archivo hosts de Windows fue restaurado con SHA256 idéntico y la caché DNS vaciada.

La política v1 final coincide byte a byte con la línea base del 24/11 (E3-DG-117); SHA256 `11b53d58d4b81485b45288de68b517981d8c19c25128490bdc583eca49d648e1`. Esto demuestra integridad de la política, no de toda la infraestructura.

## 7. Entregables e índice de evidencias

| Documento | Contenido |
|---|---|
| [Matriz_Pruebas.md](Matriz_Pruebas.md) | Casos históricos, regresión, integración y cierre |
| [Analisis_Reglas_WAF.md](Analisis_Reglas_WAF.md) | Hallazgos, refinamiento y cambios |
| [Registro_Cloud_Logging.md](Registro_Cloud_Logging.md) | Eventos, firmas y correlación |
| [Pruebas_Mauricio_Entorno_Independiente.md](Pruebas_Mauricio_Entorno_Independiente.md) | Resultados reportados del sandbox, separados del entorno oficial |
| Bitacora_Fase3_David_Guzman_ESIT.docx / .pdf | Bitácora individual; versión actualizada preparada para revisión, sustitución en GitHub pendiente |

| Identificadores | Bloque |
|---|---|
| E3-DG-01–17 | Infraestructura y pruebas originales |
| E3-DG-18–24 | Validación complementaria v2 |
| E3-DG-25–33 | Línea base, respaldos y arquitectura |
| E3-DG-34–51 | Procedencia e integridad del artefacto y código |
| E3-DG-52–65 | Falso positivo, refinamiento y revalidación |
| E3-DG-66–75 | Regresión, catálogo XSS e integridad de políticas |
| E3-DG-76–87 | Control IP y revalidación de infraestructura |
| E3-DG-88–102 | Integración funcional y eventos |
| E3-DG-103–111 | Acceso directo, navegador y manejo de bloqueos |
| E3-DG-112–117 | Retiro de accesos, restauración local e integridad v1 |
| E3-DG-118–121 | Recuperación documental e integridad de archivos históricos (01/12) |

Los rangos incluyen variantes A/B/C y diagnósticos; no equivalen a un conteo de capturas. La copia `main(6).zip` contiene 206 archivos PNG en [Evidencias/](Evidencias/), de los cuales 160 son únicos por SHA256. Se localizaron 114 de los 117 identificadores principales; faltan las capturas originales E3-DG-52, 61 y 82. Se recuperó su contenido documental el 01/12 mediante archivos históricos cuya integridad SHA256 coincide con los registros previos.

| Referencia histórica | Evidencia complementaria | Contenido |
|---|---|---|
| E3-DG-52 | E3-DG-119 | Evento original V05, firma 942260 |
| E3-DG-61 | E3-DG-120 | Respaldo de política previo a CHG-DG-02 |
| E3-DG-82 | E3-DG-121 | Evento ACCEPT posterior a CHG-DG-03 |
| Integridad de los tres archivos | E3-DG-118 | Verificación SHA256 |

Las cuatro capturas complementarias están disponibles en el material de trabajo, pero no figuran en `main(6).zip`; su incorporación al repositorio queda pendiente. No se presentan como capturas originales de noviembre. El índice definitivo se incorporará como `Indice_Evidencias.md`. Se conservarán los nombres y rutas existentes al sustituir imágenes. La sanitización se ha pospuesto: conservar originales privados, ocultar datos sensibles antes de publicar nuevas copias y revisar exposiciones previas en el historial de GitHub.

## 8. Límites y estado administrativo

- Validación independiente XSS 1100 pendiente para Fase 4.
- Commit exacto de Jhony y cierre formal R-05 de Edwin pendientes de coordinación.
- Falso positivo corregido en v2, no en v1.
- Certificado autofirmado, posibles costos de logging, propagación no medida exactamente y necesidad de nuevo acceso autorizado a v2.
- Resultados de Mauricio reportados en entorno independiente; no se agregan a los balances oficiales. No se desplegó `tarea-main` ni se ejecutó `comando gcloud.ps1` en el proyecto principal. Las propuestas nuevas de Fase 4 se mantienen fuera de esta entrega.

**Estado:** cierre técnico individual registrado el 29/11/2026, con limitaciones explícitas. Recuperación documental realizada el 01/12/2026. Sustitución de documentos, incorporación de E3-DG-118–121, índice definitivo, sanitización y actualización de Kanban pendientes. No se declara cierre grupal ni aprobación académica.

## 9. Continuidad hacia Fase 4 — Cierre y entrega final

La infraestructura implementada en Fase 2 y validada en Fase 3 constituye la línea base para la entrega final. El entorno v2 permanece cerrado al acceso externo legítimo por la regla predeterminada DENY; no se reactivarán autorizaciones temporales sin aprobación.

| Actividad de continuidad | Criterio de aceptación |
|---|---|
| Validación independiente XSS | Evento DENY atribuido a la regla XSS, con regresión SQLi y comentario legítimo |
| Cierre formal R-05 | Conciliación con Edwin de la evidencia antes/después y validación QA |
| Trazabilidad con Jhony | Identificación del commit exacto y relación con artefacto, revisión y ruta |
| Entorno final independiente | Reutilizar el digest v2 validado, sin modificar v1/v2 sin autorización |
| Acceso estable y TLS | Verificar IP reservada, DNS, certificado confiable y aislamiento efectivo |
| Operación y entrega | Arquitectura final, manual, rollback, costos, inventario, demo y evidencias de Fase 4 |

El inventario inicial de Fase 4 confirmó la IP global reservada `34.160.56.213` y la resolución DNS del hostname candidato `final.34.160.56.213.sslip.io`. Este hostname todavía no constituye un acceso final operativo. El certificado existente vence el 06/12/2026 (hora local). El servicio propuesto `waf-shield-app-final` no se ha creado; CHG-F4-DG-01 permanece pendiente de autorización. Los cambios y pruebas nuevos se registrarán exclusivamente en Fase 4, con fechas reales y evidencias E4-DG independientes.


## Complemento documental — 01/12/2026

### Control presupuestario (FinOps)

Al 01/12/2026, Google Cloud Billing Reports muestra $276.00 USD disponibles de $300.00 USD iniciales. El consumo acumulado es $24.00 USD (8%); queda el 92%. David confirma que WAF Shield Cloud es el único proyecto de la cuenta. El costo neto mostrado para el 1 de diciembre es $0.00, con beneficios aplicados; esto no implica infraestructura gratuita. La disponibilidad futura depende de la vigencia de los créditos. El desglose por servicio, vencimiento y proyección operativa quedan para Fase 4. Evidencia E3-DG-122, publicada según confirmación del estudiante el 01/12; no verificada independientemente en GitHub.

[E3-DG-122](Evidencias/E3-DG-122_Control_Presupuestario_GCP.png)

Inventario de archivos: [Índice de evidencias](Indice_Evidencias.md). La sanitización permanece pospuesta.
