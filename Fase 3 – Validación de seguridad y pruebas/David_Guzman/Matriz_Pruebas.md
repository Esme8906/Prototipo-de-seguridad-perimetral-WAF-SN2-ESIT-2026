# Matriz de pruebas — Fase 3

**Proyecto:** WAF Shield Cloud – Seguridad Perimetral para Aplicaciones en la Nube  
**Equipo:** SN-2  
**Responsable:** [@trabajodavidg](https://github.com/trabajodavidg)  
**Proyecto GCP:** `proyecto-7-waf-shield-cloud`  
**Aplicación:** `waf-shield-app` (Cloud Run, `us-central1`)  
**Punto de entrada probado:** `https://34.160.56.213` (balanceador HTTPS; certificado autofirmado de laboratorio)  
**Fecha de ejecución inicial:** 12 de noviembre de 2026 (UTC)  
**Actualización de cierre:** 29 de noviembre de 2026 (El Salvador; 30/11 UTC)  
**Fecha límite de Kanban:** 19 de noviembre de 2026

## Objetivo y alcance

Comparar solicitudes legítimas y sospechosas enviadas por el balanceador HTTPS, registrar resultados esperados y observados, y relacionar cada caso con una evidencia. Los resultados corresponden únicamente a los escenarios ejecutados; no constituyen una evaluación exhaustiva del WAF.

## Matriz consolidada

| Caso | Evidencia | Hora UTC (12/11/2026) | Tipo | Método y ruta / entrada | Esperado | Observado | Evaluación |
|---|---|---|---|---|---|---|---|
| F3-DG-01 | [E3-DG-05](Evidencias/E3-DG-05_Prueba_Trafico_Legitimo_Healthcheck.png) | 07:14:31 | Legítimo | `GET /healthcheck` | 200 | 200 | Conforme |
| F3-DG-02 | [E3-DG-06](Evidencias/E3-DG-06_Prueba_Trafico_Legitimo_Pagina_Principal.png) | 07:14:56 | Legítimo | `GET /` | 200 | 200 | Conforme |
| F3-DG-03 | [E3-DG-07](Evidencias/E3-DG-07_Prueba_Busqueda_Legitima.png) | 07:16:31 | Legítimo | `GET /search?q=universidad` | 200 | 200 | Conforme |
| F3-DG-04 | [E3-DG-08](Evidencias/E3-DG-08_Busqueda_Legitima_Con_Apostrofo.png) | 07:16:59 | Legítimo | `GET /search`, `q=O'Reilly` | 200 | 200 | Conforme |
| F3-DG-05 | [E3-DG-09](Evidencias/E3-DG-09_Prueba_SQL_Injection.png) | 16:12:25 | Sospechoso: SQLi | `GET /search`, `q=' OR 1=1 --` | 403 | 403 | Conforme |
| F3-DG-06 | [E3-DG-10](Evidencias/E3-DG-10_Prueba_XSS.png) | 16:14:11 | Sospechoso: XSS | `GET /search`, `q=<script>alert(1)</script>` | 403 | 403 | Conforme |
| F3-DG-07 | [E3-DG-13](Evidencias/E3-DG-13_Validacion_Adicional_XSS.png) | 16:27:10 | Sospechoso: XSS | `GET /search`, `q=<img src=x onerror=alert(1)>` | 403 | 403 | Conforme |
| F3-DG-08 | [E3-DG-16](Evidencias/E3-DG-16_Prueba_Adicional_XSS_SVG.png) | 16:32:12 | Sospechoso: XSS | `GET /search`, `q=<svg/onload=alert(1)>` | 403 | 403 | Conforme |

**Balance:** 4/4 solicitudes legítimas respondieron 200 y 4/4 solicitudes sospechosas respondieron 403. Se obtuvieron 8/8 resultados esperados **en los casos ejecutados**.

## Evidencias de infraestructura previas

- [E3-DG-01 — Proyecto GCP activo](Evidencias/E3-DG-01_Proyecto_GCP_Activo.png).
- [E3-DG-02 — Cloud Run e ingreso restringido](Evidencias/E3-DG-02_Configuracion_Cloud_Run.png): `internal-and-cloud-load-balancing`.
- [E3-DG-03 — Política Cloud Armor](Evidencias/E3-DG-03_Reglas_Cloud_Armor.png): SQLi prioridad 1000 `deny(403)`; XSS prioridad 1100 `deny(403)`; regla predeterminada `allow`.
- [E3-DG-04 — Asociación del backend](Evidencias/E3-DG-04_Backend_Politica_WAF.png): `waf-shield-backend` asociado a `waf-shield-policy`.

## Aclaraciones metodológicas

- Las horas corresponden a las **repeticiones documentadas** en las capturas, no a las primeras ejecuciones históricas.
- El certificado HTTPS es autofirmado; las pruebas `curl` utilizaron `-k` para omitir la validación de confianza del certificado. Esto **no** demuestra HTTPS con certificado público confiable.
- Un HTTP 403 aislado no identifica la regla aplicada; la atribución se documenta separadamente en [Registro_Cloud_Logging.md](Registro_Cloud_Logging.md).
- Las pruebas de acceso directo a Cloud Run pertenecen a evidencias previas de Fase 2; no se repitieron dentro de esta matriz de ocho casos de Fase 3.
- Los 12 enlaces relativos históricos se verificaron contra las rutas originales de `main(6).zip`; no se modifican sus nombres. La revisión de privacidad permanece pospuesta.

## Estado administrativo

**Ejecución técnica:** completada el 12/11/2026.

---

## Actualización complementaria — 22 de noviembre de 2026

### Casos complementarios (entorno v2, 22/11/2026)

| Caso | Objetivo | Fuente | Resultado observado | Estado |
|---|---|---|---|---|
| F3-DG-09 | Verificar reglas Cloud Armor v2 | `security-policies describe` | SQLi 1000 y XSS 1100 `deny(403)`, IP 2000 `allow`, default `deny(403)`; todas `preview:false` | Configuración verificada |
| F3-DG-10 | Verificar política y logging del backend | `backend-services describe` | Backend v2 asociado a política v2; logs 100 % | Configuración verificada |
| F3-DG-11 | Verificar NEG y destino | `network-endpoint-groups describe` | `waf-shield-neg-v2` → `waf-shield-app`, tag `v2-test` | Configuración verificada |
| F3-DG-12 | Verificar URL Map | `url-maps describe` | Host de pruebas → backend v2; default → backend v1 | Configuración verificada |
| F3-DG-13 | Confirmar tráfico legítimo | `gcloud logging read` | 2026-11-22T06:31:03.588061Z; HTTP 200; `ACCEPT`; prioridad 2000 | Evidencia en logs |
| F3-DG-14 | Confirmar bloqueo de solicitudes sospechosas | `gcloud logging read` | 4 eventos HTTP 403; `DENY`; prioridad 1000; 06:33:01, 06:59:18, 07:01:01, 07:01:23 UTC | Evidencia en logs; atribuibles a SQLi |
| F3-DG-15 | Confirmar revisiones de Cloud Run | `gcloud run services describe` | v1 100 % tráfico directo; v2 tag `v2-test` sin porcentaje directo | Configuración verificada |
| F3-DG-16 | Validación independiente de XSS 1100 | No se obtuvo evento con prioridad 1100 | No demostrado | Pendiente |
| F3-DG-17 | Bloqueo efectivo desde IP no autorizada | No ejecutada al 22/11 | Demostrado posteriormente (DG-REG-07 y CHG-DG-06) | PASS posterior |

**Trazabilidad:** los resultados de F3-DG-09 a F3-DG-15 proceden de las salidas de Cloud Shell compartidas en la sesión del 22/11; las capturas E3-DG-18 a E3-DG-24 están incluidas en la copia del repositorio revisada. Las horas corresponden a UTC y no deben confundirse con la hora local. Los casos de Mauricio están en documento separado.


## Recuperación y cierre técnico — 24 y 29 de noviembre de 2026

Las fechas de las pruebas nocturnas del 29/11 en El Salvador corresponden al 30/11 UTC. Los identificadores E3-DG indican evidencias de la bitácora; las capturas E3-DG-118–121 del 01/12 están pendientes de incorporación al repositorio. No se suman pruebas reutilizadas como ejecuciones nuevas.

### Falso positivo V-05 y refinamiento

| Caso | Entorno | Solicitud | Esperado | Observado | Evaluación | Evidencia |
|---|---|---|---|---|---|---|
| V-05 original (Edwin) | v1 | POST /comments, texto legítimo | 201 | 403, SQLi 1000, firma 942260 | FAIL histórico | E3-DG-52/53 |
| V05-DG-01 | v2 antes de CHG-DG-02 | POST /comments, JSON con comentario «Solicito información sobre Ingeniería Informática» | 201 | 403, SQLi 1000, firma 942260 | FAIL reproducido | E3-DG-58A/B, 59 |
| DG-REG-02 | v2 después de CHG-DG-02 | Mismo comentario reconstruido | 201 | 201 | PASS | E3-DG-64A |
| DG-REG-03 | v2 | Correlación del POST legítimo | ACCEPT 2000 | ACCEPT 2000 | PASS | E3-DG-64B, 65 |

CHG-DG-02 habilitó JSON Parsing STANDARD sin excluir /comments ni desactivar SQLi. El cuerpo original exacto de Edwin no está disponible: la reproducción utiliza el texto documentado y un cuerpo JSON reconstruido. La corrección se demuestra exclusivamente en v2; v1 no fue refinada.

### Regresión posterior al refinamiento

| Criterio | Solicitud o verificación | Esperado | Observado | Estado | Evidencia |
|---|---|---|---|---|---|
| DG-REG-01 | GET /healthcheck | 200 | 200, ACCEPT 2000 | PASS | E3-DG-63A/B |
| DG-REG-02 | POST legítimo /comments | 201 | 201 | PASS | E3-DG-64A |
| DG-REG-03 | Log del comentario legítimo | ACCEPT 2000 | ACCEPT 2000 | PASS | E3-DG-64B, 65 |
| DG-REG-04A | SQLi en URL | 403 | 403, DENY 1000, 942390 | PASS | E3-DG-66A/B |
| DG-REG-04B | SQLi en JSON /comments | 403 | 403, DENY 1000, 942390 | PASS | E3-DG-67A/B |
| DG-REG-05A | XSS en URL | 403 | 403, DENY 1000, 942431 | PASS perimetral | E3-DG-68A/B |
| DG-REG-05B | XSS en JSON /comments | 403 | 403, DENY 1000, 942431 | PASS perimetral | E3-DG-69A/B |
| DG-REG-06 | Atribución independiente a XSS 1100 | DENY 1100 | No demostrado | Pendiente Fase 4 | E3-DG-70–72 |
| DG-REG-07 | GET /healthcheck desde IP no autorizada | 403, default DENY | 403, DENY 2147483647 | PASS | E3-DG-77A/B, 78 |
| DG-REG-08 | Integridad de política v1 | Sin diferencias | SHA256 idéntico | PASS | E3-DG-74, 117 |

Balance: 9/10 criterios aprobados; no equivale a cobertura exhaustiva. Las dos pruebas XSS fueron bloqueadas por SQLi, no por la regla XSS independiente.

### Integración funcional v2

| Caso | Solicitud | Esperado | Observado | Estado | Evidencia |
|---|---|---|---|---|---|---|
| DG-INT-01 | HEAD / y comparación HTML | 200 e integridad | 200, SHA256 idéntico | PASS | E3-DG-88A/B, 89 |
| DG-INT-02 | GET /healthcheck | 200 | 200 | PASS | E3-DG-81A/B |
| DG-INT-03 | POST /login válido | 200 y token | 200 y token | PASS | E3-DG-95A/B |
| DG-INT-04 | POST /login inválido | 401 | 401 | PASS | E3-DG-97A/B |
| DG-INT-05 | GET /dashboard con token | 200 | 200 | PASS | E3-DG-96A/B |
| DG-INT-06 | GET /dashboard sin token | 401 | 401 | PASS | E3-DG-98A/B |
| DG-INT-07 | GET /search legítimo | 200 | 200 | PASS | E3-DG-99A/B |
| DG-INT-08 | POST /comments legítimo | 201 | 201 | PASS (reutilizado) | E3-DG-64A/B |
| DG-INT-09 | GET /admin | 403 de aplicación | 403, ACCEPT 2000 en WAF | PASS | E3-DG-100A/B |
| DG-INT-10 | SQLi URL y JSON | 403 | 403, DENY 1000 | PASS (reutilizado) | E3-DG-66/67 |
| DG-INT-11 | XSS URL y JSON | 403 | 403, DENY 1000 | PASS perimetral (reutilizado) | E3-DG-68/69 |
| DG-INT-12 | Búsqueda SQLi desde Chrome | 403 manejado por frontend | 403, DENY 1000; HTML mostrado como texto | PASS con mejora de UX pendiente | E3-DG-110A/B/C |
| DG-R22 | GET directo a URL etiquetada run.app | Sin acceso al aplicativo | 404 | PASS para ruta y origen probados | E3-DG-103A/B |

Los seis eventos de AUT-DG-04 se consolidaron en E3-DG-102. El portal desde Chrome respondió 200 y ACCEPT 2000 (E3-DG-109A/B). No se afirma persistencia de sesiones ni protección universal contra bypass. El commit exacto de Jhony sigue pendiente aunque nueve archivos comunes coinciden por SHA256 (E3-DG-51).

### Retiro de autorizaciones temporales — CHG-DG-06

| Verificación | Hora UTC 30/11 | Resultado | Estado | Evidencia |
|---|---|---|---|---|
| Respaldo y eliminación regla 2000 | — | Regla ausente, JSON STANDARD y reglas 1000/1100/default conservadas | PASS | E3-DG-112/113 |
| Primer GET /healthcheck Cloud Shell | 04:39:07 | 200, ACCEPT 2000 anterior | FAIL transitorio | E3-DG-114A/B-DIAG |
| Reintento Cloud Shell | 04:47:14 | 403, DENY 2147483647 | PASS | E3-DG-114A/B |
| GET /healthcheck Chrome | 04:50:11 | 403, DENY 2147483647 | PASS | E3-DG-115A/B |
| Restauración hosts y caché DNS Windows | — | SHA256 original idéntico; caché vaciada | PASS | E3-DG-116A/B/C |
| Política producción v1 | — | SHA256 idéntico a línea base 24/11; diff vacío | PASS | E3-DG-117 |

Entre el primer intento y el reintento transcurrieron 8 min 7 s; no es una medición exacta de propagación. El estado final de v2 no contiene reglas ALLOW temporales. No se afirma que toda la infraestructura v1 sea idéntica: la comparación final corresponde a su política WAF.

## Estado de cierre

Bloque técnico individual previsto completado el 29/11/2026 (hora local). Recuperación documental realizada el 01/12/2026; publicación de las cuatro capturas complementarias, índice, sanitización y cierre documental pendientes. R-05 requiere validación formal de QA; XSS 1100 independiente, commit exacto y mecanismo de acceso autorizado para Fase 4 siguen pendientes. El certificado autofirmado y los posibles costos de logging son limitaciones del prototipo. Los casos del entorno independiente de Mauricio no forman parte de estos balances.

## Conciliación documental — 1 de diciembre de 2026

Se verificaron los hashes SHA256 de tres archivos históricos y se consultó su contenido sin repetir pruebas ni modificar GCP. Las capturas originales faltantes no se consideran localizadas; las siguientes referencias complementarias documentan su recuperación con fecha real del 01/12/2026.

| Referencia histórica | Complemento pendiente de publicación | Resultado recuperado |
|---|---|---|
| E3-DG-52 | E3-DG-119 | POST /comments, 19/11, HTTP 403, v1, DENY 1000, firma 942260 |
| E3-DG-61 | E3-DG-120 | Respaldo v2 anterior a CHG-DG-02, sin JSON Parsing explícito |
| E3-DG-82 | E3-DG-121 | GET /healthcheck, 30/11 UTC, HTTP 200, v2, ACCEPT 2000 |
| Integridad de los tres archivos | E3-DG-118 | Tres hashes SHA256 coincidentes |

Estas referencias no representan ejecuciones nuevas ni incrementan los balances. El índice `Indice_Evidencias.md` se incorporará por separado. Las rutas originales de las imágenes se conservan; la sanitización se ha pospuesto y no se certifica su aptitud para publicación pública.

## Continuidad hacia Fase 4 — Criterios de aceptación pendientes

| Actividad | Criterio de aceptación | Estado al 01/12 |
|---|---|---|
| DG-REG-06 / F3-DG-16 | DENY atribuible a regla XSS independiente; conservar bloqueo SQLi en URL y JSON y POST legítimo 201 | Pendiente |
| R-05 (QA) | Edwin valida formalmente la corrección antes/después en entorno autorizado | Pendiente |
| Trazabilidad de Jhony | Commit exacto relacionado con digest, revisión y ruta | Pendiente |
| Entorno final | Servicio independiente con digest v2 validado, política propia y pruebas de integración y regresión | Propuesto, no desplegado |
| Acceso y TLS | IP reservada, DNS, certificado confiable y aislamiento efectivo verificados | Inventario inicial; TLS y aislamiento pendientes |
| Operación | Evidencias de logging, costos, rollback y demo final | Pendiente |

La línea base de Fase 2 y los resultados de Fase 3 se conservan como antecedentes, no como pruebas ejecutadas en el futuro entorno final. La IP reservada `34.160.56.213` y la resolución del hostname candidato `final.34.160.56.213.sslip.io` se verificaron en el inventario inicial de Fase 4; no constituyen un endpoint final operativo. CHG-F4-DG-01 sigue pendiente de autorización. Las nuevas pruebas se documentarán exclusivamente en Fase 4 con evidencias E4-DG y fechas reales. No se declara cierre grupal ni aprobación académica.


## Complemento documental — 01/12/2026

La línea base financiera de Fase 4 es de $276.00 USD en créditos disponibles; véase [README](README.md) y [E3-DG-122](Evidencias/E3-DG-122_Control_Presupuestario_GCP.png). No constituye una prueba técnica adicional.

Inventario de archivos: [Índice de evidencias](Indice_Evidencias.md). La sanitización permanece pospuesta.
