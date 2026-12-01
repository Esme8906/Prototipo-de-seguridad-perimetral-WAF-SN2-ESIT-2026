# Registro de Cloud Logging — Fase 3

**Proyecto:** WAF Shield Cloud — Equipo SN-2  
**Responsable:** [@trabajodavidg](https://github.com/trabajodavidg)  
**Proyecto GCP:** `proyecto-7-waf-shield-cloud`  
**Backend inicial (v1):** `waf-shield-backend`  
**Política inicial (v1):** `waf-shield-policy`  
**Fecha de las consultas iniciales:** 12 de noviembre de 2026 (UTC)  
**Actualización de cierre:** 29/11/2026 (El Salvador), 30/11/2026 (UTC)  
**Conciliación documental:** 01/12/2026  
**Fecha límite de Kanban:** 19 de noviembre de 2026

## 1. Objetivo

Recuperar eventos de Cloud Logging relacionados con pruebas realizadas a través del balanceador HTTPS, documentar los filtros e intervalos consultados y atribuir acciones de Cloud Armor únicamente cuando los registros lo permitan.

## 2. Configuración del backend

En [E3-DG-11 — Verificación de logging](Evidencias/E3-DG-11_Verificacion_Logging_Backend.png), ejecutada a las **16:18:24 UTC**, se observó:

```yaml
logConfig:
  enable: true
  optionalMode: EXCLUDE_ALL_OPTIONAL
  sampleRate: 1.0
name: waf-shield-backend
securityPolicy: https://www.googleapis.com/compute/v1/projects/proyecto-7-waf-shield-cloud/global/securityPolicies/waf-shield-policy
```

`sampleRate: 1.0` indica muestreo configurado al 100 % para solicitudes elegibles; no garantiza por sí solo que cualquier consulta devuelva eventos.

## 3. Consultas y resultados

### E3-DG-12 — Eventos HTTP 403 del balanceador

**Consulta ejecutada:** 12/11/2026, **16:20:28 UTC**.  
**Intervalo:** `2026-11-12T16:10:00Z` a `2026-11-12T16:17:00Z` (inclusive en los filtros utilizados).  
**Filtro:**

```text
resource.type="http_load_balancer"
AND timestamp>="2026-11-12T16:10:00Z"
AND timestamp<="2026-11-12T16:17:00Z"
AND httpRequest.status=403
```

**Resultado:** cuatro eventos HTTP 403 relacionados con las pruebas, con política `waf-shield-policy`, `outcome: DENY`, prioridad 1000 y `statusDetails: denied_by_security_policy`.

| Marca UTC del evento | Solicitud identificada | Prioridad | Firma visible |
|---|---|---|---|
| 16:10:36.572038 | SQLi, ejecución inicial | 1000 | `owasp-crs-v030301-id942180-sqli` |
| 16:12:09.927886 | SQLi, ejecución adicional | 1000 | `owasp-crs-v030301-id942180-sqli` |
| 16:12:25.903376 | SQLi, caso F3-DG-05 | 1000 | `owasp-crs-v030301-id942180-sqli` |
| 16:14:11.705859 | XSS `script`, caso F3-DG-06 | 1000 | `owasp-crs-v030301-id942431-sqli` |

**Evidencia:** [E3-DG-12](Evidencias/E3-DG-12_Consulta_Eventos_WAF.png). Las marcas incluyen fracciones de segundo leídas de la captura.

### E3-DG-14 — Correlación del XSS `img`

**Consulta ejecutada:** 12/11/2026, **16:28:38 UTC**.  
**Intervalo:** `16:26:00Z` a `16:29:00Z`.  
**Filtro adicional:** `httpRequest.status=403`.

**Evento identificado:** `2026-11-12T16:27:10.195881Z`; ruta `/search`, parámetro `q` con `<img src=x onerror=alert(1)>` codificado en URL; `outcome: DENY`, prioridad **1000**, firma `owasp-crs-v030301-id942431-sqli`.

**Evidencia:** [E3-DG-14](Evidencias/E3-DG-14_Correlacion_XSS_Cloud_Armor.png).

### E3-DG-15 — Búsqueda de eventos de prioridad 1100

**Consulta ejecutada:** 12/11/2026, **16:30:42 UTC**.  
**Intervalo:** `2026-11-12T00:00:00Z` a `2026-11-13T00:00:00Z` (extremo superior excluido).  
**Filtro:**

```text
resource.type="http_load_balancer"
AND timestamp>="2026-11-12T00:00:00Z"
AND timestamp<"2026-11-13T00:00:00Z"
AND jsonPayload.enforcedSecurityPolicy.priority=1100
```

**Resultado:** sin eventos devueltos por esta consulta. No se puede concluir de ello que la regla XSS esté deshabilitada o no funcione.

**Evidencia:** [E3-DG-15](Evidencias/E3-DG-15_Busqueda_Eventos_Regla_XSS.png).

### E3-DG-17 — Correlación del XSS `svg`

**Consulta ejecutada:** 12/11/2026, **16:33:29 UTC**.  
**Intervalo:** `16:31:00Z` a `16:34:00Z`.  
**Filtro adicional:** `httpRequest.status=403`.

**Evento identificado:** `2026-11-12T16:32:12.420508Z`; ruta `/search`, parámetro `q` con `<svg/onload=alert(1)>` codificado en URL; `outcome: DENY`, prioridad **1000**, firma `owasp-crs-v030301-id942432-sqli`.

**Evidencia:** [E3-DG-17](Evidencias/E3-DG-17_Correlacion_XSS_SVG_Cloud_Armor.png).

## 4. Interpretación y límites

- Los eventos de E3-DG-12, E3-DG-14 y E3-DG-17 permiten relacionar solicitudes concretas con acciones `DENY` de Cloud Armor por coincidencia de marca UTC, ruta, parámetro y código HTTP.
- Los tres payloads XSS ensayados fueron bloqueados por la regla **SQLi prioridad 1000**. No se obtuvo un evento que demuestre la aplicación independiente de la regla XSS prioridad 1100.
- La ausencia de resultados de E3-DG-15 es un resultado de búsqueda, **no** evidencia de que la regla 1100 sea defectuosa.
- No se modificó ninguna regla como parte de estas consultas.

## 5. Comando reutilizable de consulta

```bash
gcloud logging read \
  'resource.type="http_load_balancer"
   AND timestamp>="2026-11-12T16:10:00Z"
   AND timestamp<="2026-11-12T16:17:00Z"
   AND httpRequest.status=403' \
  --project=proyecto-7-waf-shield-cloud \
  --limit=20 \
  --format="yaml(timestamp,httpRequest.requestUrl,httpRequest.status,jsonPayload.enforcedSecurityPolicy,jsonPayload.statusDetails)"
```

Este comando consulta registros existentes y no altera la configuración.

## 6. Estado de la tarjeta Kanban

**Objetivo técnico de trazabilidad:** alcanzado el 12/11/2026 para los eventos identificados.  
**Resultado:** registros atribuibles recuperados, con política, prioridad, firma, acción y URL.  
**Limitación:** sin eventos observados de prioridad 1100 en el intervalo consultado.

---

## Actualización complementaria — 22 de noviembre de 2026

### Consulta de eventos v2 — 22/11/2026

Filtro utilizado:

```text
resource.type="http_load_balancer" AND resource.labels.backend_service_name="waf-shield-backend-v2" AND jsonPayload.enforcedSecurityPolicy.name="waf-shield-policy-v2"
```

| Timestamp UTC | HTTP | Outcome | Prioridad | Detalle |
|---|---:|---|---:|---|
| 2026-11-22T06:31:03.588061Z | 200 | ACCEPT | 2000 | `response_sent_by_backend` |
| 2026-11-22T06:33:01.978616Z | 403 | DENY | 1000 | `denied_by_security_policy` |
| 2026-11-22T06:59:18.337740Z | 403 | DENY | 1000 | `denied_by_security_policy` |
| 2026-11-22T07:01:01.967440Z | 403 | DENY | 1000 | `denied_by_security_policy` |
| 2026-11-22T07:01:23.232046Z | 403 | DENY | 1000 | `denied_by_security_policy` |

**Interpretación:** Cloud Armor v2 registró una solicitud aceptada por la regla de IP y cuatro denegadas por SQLi. La consulta no muestra un bloqueo atribuible a la prioridad XSS 1100. Esta tabla reproduce la salida compartida por Cloud Shell; conservar capturas o exportación de logs como evidencia primaria. Logging del backend v2: `enable:true`, `sampleRate:1.0`, `optionalMode:EXCLUDE_ALL_OPTIONAL`.

---

## 7. Recuperación y cierre técnico — 24 y 29 de noviembre de 2026

Registro complementario basado en las salidas de Cloud Shell compartidas durante la recuperación. Las fechas nocturnas del 29/11 en El Salvador corresponden al 30/11 UTC. Las referencias E3-DG-25 en adelante conservan sus identificadores históricos. El inventario del ZIP main(6) confirma 206 rutas PNG (160 contenidos únicos); las cuatro recuperaciones del 01/12 se mantienen pendientes de publicación.

### 7.1. Método de correlación

Se consultó `resource.type="http_load_balancer"` y, cuando estaba disponible, el identificador exacto `trace="projects/proyecto-7-waf-shield-cloud/traces/TRACE_ID"`. Para respuestas sin encabezado de traza se utilizaron backend, URL, estado HTTP, intervalo UTC y, cuando correspondía, IP de origen. Se verificaron `httpRequest.status`, `jsonPayload.enforcedSecurityPolicy` (nombre, acción, outcome, prioridad y firmas cuando aparecen), `jsonPayload.statusDetails` y `resource.labels.backend_service_name`.

En v2 el backend es `waf-shield-backend-v2`, la política `waf-shield-policy-v2` y el hostname de laboratorio `v2-test.waf-shield.test`. E3-DG-29 y 86 verifican logging habilitado, sampleRate 1.0. Las IP de origen y huellas TLS se omiten en esta versión de publicación. Las firmas abreviadas 942xxx corresponden a identificadores `owasp-crs-v030301-id942xxx-sqli`.

### 7.2. V-05: antes y después del refinamiento

| Fecha/hora UTC | Entorno y solicitud | HTTP | Outcome / prioridad | Firma / detalle | Trace ID | Evidencia |
|---|---|---:|---|---|---|---|
| 19/11 15:40:07.975430 | v1 POST /comments | 403 | DENY 1000 | 942260; body_denied_by_security_policy | `a780cbe5a46aeac4d8edb828975d0e90` | E3-DG-52/53 |
| 24/11 22:17:57 | v2 POST /comments reconstruido | 403 | DENY 1000 | 942260; body_denied_by_security_policy | `0898756ce8aea27dd90d51da254cf8b7` | E3-DG-58A/B, 59 |
| 24/11 22:35:02 | v2 POST /comments después de CHG-DG-02 | 201 | ACCEPT 2000 | response_sent_by_backend | `0f3b2114f11d4c9839b753ab5a91df76` | E3-DG-64A/B, 65 |

Texto legítimo documentado: «Solicito información sobre Ingeniería Informática». El cuerpo serializado y Content-Type originales de Edwin no están disponibles; la reproducción empleó un JSON reconstruido. CHG-DG-02 habilitó JSON Parsing STANDARD en v2 sin excluir /comments. El resultado demuestra la corrección del caso reproducido en v2, no en v1. El fragmento exacto que activó la firma no está disponible. R-05 requiere cierre formal por QA.

### 7.3. Regresión posterior a CHG-DG-02 (v2)

| Fecha/hora UTC | Caso | HTTP | Outcome / prioridad | Firma | Trace ID | Evidencia |
|---|---|---:|---|---|---|---|
| 24/11 22:29:02 | DG-REG-01 healthcheck | 200 | ACCEPT 2000 | — | `d7554a3ef571bd076dcc344aa5199da0` | E3-DG-63A/B |
| 24/11 22:39:52 | DG-REG-04A SQLi URL | 403 | DENY 1000 | 942390 | `66f2c3924c72e10af4da9a634a1642fb` | E3-DG-66A/B |
| 24/11 22:44:09 | DG-REG-04B SQLi JSON | 403 | DENY 1000 | 942390 | `5e7cef333d84958c88848489876b631a` | E3-DG-67A/B |
| 24/11 22:46:40 | DG-REG-05A XSS URL | 403 | DENY 1000 | 942431 | `e1c18b60e19d4f7915c63c34d601e28e` | E3-DG-68A/B |
| 24/11 22:48:38 | DG-REG-05B XSS JSON | 403 | DENY 1000 | 942431 | `904459453f691ae28f51a19c23e9496f` | E3-DG-69A/B |
| 30/11 01:36:00 | DG-REG-07 IP no autorizada | 403 | DENY 2147483647 | — | `fac4f0dffc28269ae22ec66d232244ac` | E3-DG-77A/B, 78 |
| 30/11 01:45:21.273863 | healthcheck tras CHG-DG-03 | 200 | ACCEPT 2000 | — | `f9855b3cd074c9445767288aa678e789` | E3-DG-81A/B, 82 |

DG-REG-02/03 corresponden al mismo POST legítimo de 7.2; no son dos solicitudes nuevas. DG-REG-08 es una comparación de configuración v1 (E3-DG-74 y 117), no un evento HTTP. Balance de criterios: 9/10 aprobados; DG-REG-06 (atribución independiente a XSS 1100) no demostrado. Los bloqueos XSS observados fueron atribuidos a SQLi 1000. El catálogo y la configuración de XSS se documentan en E3-DG-70–72, pero no sustituyen un evento DENY 1100.

### 7.4. Integración funcional y navegador (v2)

| Fecha/hora UTC 30/11 | Solicitud | HTTP | Outcome / prioridad | Trace ID | Evidencia |
|---|---|---:|---|---|---|
| 02:10:48 | HEAD / | 200 | ACCEPT 2000 | `532e714109b448ed613d75a11ea1650b` | E3-DG-88A/B |
| 03:27:58 | POST /login válido | 200 | ACCEPT 2000 | `6c82c1d2c3db6c455a6e5b116b0c640f` | E3-DG-95A/B |
| 03:31:52 | GET /dashboard con token | 200 | ACCEPT 2000 | `f6d5938a2c4178ea059e2bdd7e139cbc` | E3-DG-96A/B |
| 03:35:47 | POST /login inválido | 401 | ACCEPT 2000 | `903f412dd8829202594ecb01c3115c91` | E3-DG-97A/B |
| 03:38:47 | GET /dashboard sin token | 401 | ACCEPT 2000 | `cfd91474002b203f645dd953c984531f` | E3-DG-98A/B |
| 03:41:23 | GET /search legítimo | 200 | ACCEPT 2000 | `95b42ae5c754e5706e58c6c453e61425` | E3-DG-99A/B |
| 03:43:41 | GET /admin | 403 | ACCEPT 2000 | `930dafe2c180ae0a9d09bf7498c1ecce` | E3-DG-100A/B |
| 04:19:43.145962 | GET / desde Chrome | 200 | ACCEPT 2000 | `d732ff83310a2dd0eace7e5a065edd84` | E3-DG-109A/B |
| 04:27:39.949301 | GET /search SQLi desde Chrome | 403 | DENY 1000 | `42547fdec6a46cf343a64e87256b7dc4` | E3-DG-110A/B/C |

El 403 de /admin es de aplicación: ACCEPT y response_sent_by_backend. El 403 SQLi desde Chrome es perimetral: firma 942390 y denied_by_security_policy. El frontend mostró el HTML del rechazo como texto; mejora de UX pendiente. El acceso directo probado a run.app devolvió 404 (E3-DG-103A/B); no se atribuye ese resultado a Cloud Armor. No se publican tokens ni credenciales.

### 7.5. Comportamiento transitorio y retiro de accesos

| Fecha/hora UTC | Cambio / evento | HTTP | Outcome / prioridad | Trace ID | Evidencia |
|---|---|---:|---|---|---|
| 24/11 22:11:09 | CHG-DG-01 primer healthcheck | 403 | DENY default | — | E3-DG-56A/B |
| 24/11 22:14:32 | CHG-DG-01 reintento | 200 | ACCEPT 2000 | `d671c425ae0166fb19667b131540ad5f` | E3-DG-57A/B |
| 30/11 03:20:11 | CHG-DG-04 primer healthcheck | 403 | DENY default | `6dbb0cfb009349d4984075122eff4c0f` | E3-DG-93A/B |
| 30/11 03:23:00 | CHG-DG-04 reintento | 200 | ACCEPT 2000 | `afa6ed76c2229e557f1b6e4542fd6d8b` | E3-DG-94A/B |
| 30/11 04:39:07.416058 | CHG-DG-06 primer healthcheck Cloud Shell | 200 | ACCEPT 2000 anterior | `387c772fc182d3b78412a66e0e7da668` | E3-DG-114A/B-DIAG |
| 30/11 04:47:14.682819 | CHG-DG-06 reintento Cloud Shell | 403 | DENY 2147483647 | `193ec108f1f44d7e6b98dd8841b137d2` | E3-DG-114A/B |
| 30/11 04:50:11.159033 | CHG-DG-06 healthcheck Chrome | 403 | DENY 2147483647 | `95795dfabe87b8621fb7593763f3e803` | E3-DG-115A/B |

Los dos últimos eventos tienen statusDetails denied_by_security_policy, backend v2 y política v2. Insert IDs respectivos: `3bvlkag1yqimkg` y `r97li9g26xlyo4`. El evento diagnóstico tiene insert ID `6en2szfl1eibu` y response_sent_by_backend. Entre los intentos Cloud Shell transcurrieron 8 min 7 s; esto no mide la duración exacta de propagación. H-DG-72: comportamiento compatible con propagación de configuración, causa exacta no confirmada. No se aplicaron cambios adicionales para resolverlo. E3-DG-113 verifica ausencia de regla 2000, fingerprint final `3FTnKZztZ5c=` y JSON STANDARD. E3-DG-116A/B/C documenta restauración local; E3-DG-117 verifica integridad de la política v1.

## 8. Resguardo e integridad de registros

Los siguientes archivos se reportaron guardados en Cloud Shell durante las sesiones. Los hashes corresponden a los originales, no a copias anonimizadas. El 01/12 se verificaron nuevamente en Cloud Shell los archivos E3-DG-52 y E3-DG-81, además del respaldo E3-DG-61. Los demás hashes se conservan como registros históricos; no se recalcularon en esta edición.

| Archivo | SHA256 registrado | Evidencia |
|---|---|---|
| E3-DG-52_V05_Evento_Original_Cloud_Logging.json | `f49bee0ddecac7d2910e8b84d21bf9fb95abe3f1b1d34ef192c467d7249e2fe1` | E3-DG-53 |
| E3-DG-58_V05_Evento_Reproducido_v2_Cloud_Logging.json | `b77e894aac387d803438e06511acf158e32ba5a3239e13eb30d7923487a7bf6f` | E3-DG-59 |
| E3-DG-64_V05_Evento_Posterior_Refinamiento_v2_Cloud_Logging.json | `c3305b557312f275c147d5b6bea76199953206acd147938ca622340f42e84fea` | E3-DG-65 |
| E3-DG_Regresion_Seguridad_Post_CHG-DG-02.json | `85fd974ae23677a1e27b21fda4a257e6ad38b56d378f75b47a87472c0e23d9dd` | E3-DG-73 |
| E3-DG-77_Evento_IP_No_Autorizada_Cloud_Logging.json | `e7ade3d188ff96dcba919b32f74630ff5eca48a08e3ace5c5b4debf905eb712b` | E3-DG-78 |
| E3-DG-81_Evento_ACCEPT_Post_CHG-DG-03_Cloud_Logging.json | `23091fac5a24ac0cfee6369e594015a83ebca4cbf956567ec3268dd89218b1b7` | E3-DG-82 |
| E3-DG-102_Integracion_Funcional_AUT-DG-04_Cloud_Logging.json | `c85d94ffda28aa581acd4f0c2f327b1855d57b2524604af6c45f08f7cc106c2c` | E3-DG-102 |
| E3-DG-111_Validacion_Navegador_Cloud_Logging.json | `b6a8f9da37f6351a53aba7a5d9cd82a79deaf7443e461893fed1cb153474954f` | E3-DG-111 |

Los eventos finales CHG-DG-06 se documentaron mediante salidas de consulta y capturas; no consta una exportación JSON consolidada adicional con hash. Antes de publicar, revisar capturas y archivos para ocultar IP de clientes, huellas TLS, credenciales, tokens y datos personales. Mantener originales en resguardo restringido; calcular hashes separados para copias saneadas si se generan.

## 9. Cierre y recomendaciones

- Trazabilidad de los casos identificados: alcanzada dentro del alcance individual. No equivale a cobertura universal ni a cierre formal de R-05 por QA.
- Logging al 100 % configurado para ambos backends en las verificaciones realizadas; evaluar volumen, retención y costos reales en Fase 4. No se ha calculado un costo efectivo.
- Verificar configuración y registros después de cada cambio; no asumir propagación instantánea ni un plazo fijo.
- Mantener separado el entorno independiente de Mauricio. No atribuir sus resultados a las políticas oficiales v1/v2.
- Pendientes: XSS independiente, commit exacto de Jhony, acceso autorizado para Fase 4, revisión del certificado autofirmado y publicación/verificación de evidencias. Actualizar Kanban con fecha real y enlaces después de publicar.

## 10. Conciliación documental — 01/12/2026

Las recuperaciones corresponden a archivos históricos conservados en Cloud Shell, no a nuevas solicitudes HTTP. Se mantienen las fechas originales de los eventos y la fecha real de recuperación.

| Referencia histórica | Evidencia complementaria | Resultado |
|---|---|---|
| E3-DG-52 | [E3-DG-119](Evidencias/E3-DG-119_Recuperacion_Documental_Firma_SQLi_942260_V05.png) | Evento original V05, DENY 1000, firma 942260 |
| E3-DG-61 | [E3-DG-120](Evidencias/E3-DG-120_Recuperacion_Documental_Respaldo_Pre_CHG-DG-02.png) | Respaldo previo al refinamiento |
| E3-DG-82 | [E3-DG-121](Evidencias/E3-DG-121_Recuperacion_Documental_Evento_ACCEPT_Post_CHG-DG-03.png) | Evento ACCEPT 2000, GET health, HTTP 200 |
| Integridad | [E3-DG-118](Evidencias/E3-DG-118_Verificacion_Integridad_Archivos_Recuperados.png) | Verificación SHA256 de los tres archivos |

El respaldo `waf-shield-policy-v2-pre-CHG-DG-02-20261124.yaml` tiene SHA256 registrado `d6e860f8fe921f18e86e6438350f34bbf885234a37e699de4237f64e2a6caece`. No contiene configuración explícita de JSON Parsing. Se corrige la transcripción histórica del hash E3-DG-52 en el apartado 8, sin modificar el archivo original.

El paquete privado contiene 164 imágenes únicas, incluidas las cuatro complementarias. Los cuatro enlaces anteriores son destinos previstos, no confirmación de publicación. La sanitización queda pospuesta; conservar originales en resguardo restringido.

## 11. Continuidad hacia Fase 4 — Cierre y entrega final

| Actividad pendiente | Evidencia o criterio de aceptación |
|---|---|
| Inventario previo al cambio | Configuración de backend, política, logging, DNS y TLS registrada antes de modificar recursos |
| Entorno final propuesto | Correlación de solicitudes con `waf-shield-backend-final` y `waf-shield-policy-final`, únicamente después de autorización y despliegue |
| XSS independiente | Evento DENY atribuido a la regla XSS propuesta de prioridad 900; repetir regresión SQLi y tráfico legítimo |
| R-05 | Validación formal con Edwin y evidencia del caso legítimo |
| Integración | Commit exacto de Jhony y digest del artefacto desplegado |
| Acceso y TLS | Verificar hostname final, certificado, acceso directo y alcance de exposición; ALLOW predeterminado no implica acceso exclusivo del equipo |
| Costos y retención | Medir volumen real de logs, retención y costos; justificar muestreo |
| Rollback | Registrar configuración anterior y posterior, autorización y resultado de reversión si procede |

Registrar cada evento nuevo con timestamp UTC, método, ruta, HTTP, backend, política, outcome, prioridad, firma cuando exista, statusDetails, trace e identificador de evidencia. Diferenciar respuesta de aplicación y rechazo perimetral. No publicar credenciales ni datos privados.

CHG-F4-DG-01 permanece pendiente de autorización. No se incorporan resultados futuros a la matriz histórica de Fase 3. La regresión permanece en 9/10 y R-05 no se declara cerrado formalmente.


## Complemento documental — 01/12/2026

### Control presupuestario (FinOps)

Al 01/12/2026, Google Cloud Billing Reports muestra $276.00 USD disponibles de $300.00 USD iniciales. El consumo acumulado es $24.00 USD (8%); queda el 92%. David confirma que WAF Shield Cloud es el único proyecto de la cuenta. El costo neto mostrado para el 1 de diciembre es $0.00, con beneficios aplicados; esto no implica infraestructura gratuita. La disponibilidad futura depende de la vigencia de los créditos. El desglose por servicio, vencimiento y proyección operativa quedan para Fase 4. Evidencia E3-DG-122, publicada según confirmación del estudiante el 01/12; no verificada independientemente en GitHub.

[E3-DG-122](Evidencias/E3-DG-122_Control_Presupuestario_GCP.png)

Inventario de archivos: [Índice de evidencias](Indice_Evidencias.md). La sanitización permanece pospuesta.
