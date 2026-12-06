# Tarjeta Kanban — Fase 4 — R4-FINAL-QA

## Refinamiento WAF, control de IP V2 y arquitectura final

| Campo | Registro |
|---|---|
| Proyecto | WAF Shield Cloud |
| Equipo | SN-2 — ESIT |
| Responsable | David Guzmán |
| Rol | Ingeniero de Infraestructura Jr. |
| Entrega interna | 03/12/2026 |
| Entrega final | 06/12/2026 |
| Corte documental | 05/12/2026 |
| Estado | Cierre del alcance individual ejecutado |

## 1. Objetivo

Entregar la infraestructura de seguridad perimetral WAF V2 implementada, con conectividad HTTPS, control de acceso, entorno QA Gateway y trazabilidad de las validaciones y configuraciones.

## 2. Resultados de infraestructura

- WAF V2 operativo: seis reglas; P900/P1000/P1100 DENY, P2000/P2050 ALLOW y regla predeterminada DENY.
- QA Gateway operativo mediante IAP y OS Login; 31 paquetes adicionales instalados y verificados.
- R-05 R3 implementado: cuatro exclusiones SQLi, acción deny(403), preview false.
- Bitácora individual R4-FINAL-QA con integridad SHA256 verificada.

## 3. Tablero Kanban de cierre

| Aportes individuales concluidos — David | Aportes colaborativos demostrados | Responsabilidades de otros integrantes |
|---|---|---|
| Renovación TLS, HTTPS y enrutamiento V2 | Mauricio: diseño de scripts y refinamiento R-05 | Edwin: cierre formal QA confirmado el 05/12/2026; matriz y publicación reportadas |
| Revisión de scripts 01/02; 52 pruebas simuladas y de portabilidad | Mauricio: confirmación de cuatro exclusiones P1000 | Julissa: coordinación y entrega grupal |
| Implementación P900/P2000; gestión y retiro P2100 | Mauricio: consulta habitual HTTP 201 | |
| Verificación de siete archivos de Jhony frente a imagen Cloud Run | Mauricio: regresión SQLi HTTP 403 (942180) | |
| QA Gateway, VPC, firewall, IAP y OS Login | Mauricio: caso borde HTTP 403 (942440) y propuesta de conservar la firma | |
| P2050 y cuatro pruebas funcionales previas a R3 | Jhony: desarrollo de aplicación V2 y pruebas funcionales | |
| Instalación autenticada de 31 paquetes (12 + 19) | Edwin: identificación de falsos positivos originales R-05 y validación posterior de P1000, comentario 201 y SQLi 403 | |
| Ejecución autorizada de R-05 R3, respaldo y verificación | | |
| Consolidación R3, publicación inicial y bitácora R4-FINAL-QA | Edwin: XSS 403 por P900 posterior a R3 reportado | |

## 4. Criterios de aceptación demostrados

- [x] HTTPS y enrutamiento V2 verificados.
- [x] Retiro P2100 y bloqueo predeterminado demostrado.
- [x] QA Gateway operativo y autorización P2050.
- [x] Pruebas individuales previas a R3: salud 200, comentario 201, SQLi 403 y XSS 403.
- [x] Instalación de 31 paquetes y pruebas básicas de herramientas.
- [x] R-05 R3 ejecutado con salida 0; respaldo y manifiesto 3/3 OK.
- [x] Mauricio: verificación posterior de P1000 y consulta habitual 201 (19:50:43 UTC).
- [x] Mauricio: regresión SQLi 403, firma 942180 (19:47:39 UTC).
- [x] Mauricio: caso borde 403, firma 942440 (19:46:36 UTC), documentado como limitación.
- [x] Edwin: cierre QA comunicado; cuatro exclusiones P1000, comentario 201 y SQLi 403 corroborados mediante capturas. XSS posterior a R3 reportado; captura P900 histórica del 03/12.
- [x] Bitácora R4-FINAL-QA: integridad SHA256 1/1 OK.

## 5. Evidencias y entregables

| Referencia | Registro técnico |
|---|---|
| E11 | QA Gateway: configuración VM y firewall |
| E12 | P2050 y pruebas individuales previas a R3 |
| E13 | Instalación y validación de herramientas QA |
| E14 | Ejecución R-05 R3, respaldo y configuración posterior |
| E15 | [Bitácora R4-FINAL-QA](../documentacion/WAF-Shield-Cloud-SN2-Fase4-Bitacora-David-Guzman-R4-FINAL-QA.docx) y [manifiesto](../documentacion/SHA256SUMS-bitacora-final-qa) |
| E16 | Mauricio: registro y capturas de pruebas posteriores a R3 |
| E17 | Edwin: cuatro capturas y [confirmación escrita](../evidencias/06-validaciones-colaborativas/Edwin-Gomez/E4-EG-QA-05-Confirmacion-Cierre-QA.txt); [manifiesto](../evidencias/06-validaciones-colaborativas/Edwin-Gomez/SHA256SUMS-edwin-qa) 5/5 OK |

SHA256 de bitácora: `f041d229af42e2888f9aba6681b46bf6db50ed70f34bc623b73f2d9ae6ffbfed`.

Las referencias E11–E17 identifican grupos documentales, no rutas remotas verificadas.

## 6. Coordinación y limitaciones

Mi aporte comprende infraestructura, revisión técnica, ejecución autorizada, verificación y documentación. Mauricio diseñó el refinamiento y ejecutó las pruebas posteriores; Jhony desarrolló la aplicación; Edwin ejecutó las validaciones QA y confirmó su cierre el 05/12/2026. La reprueba XSS posterior a R3, la matriz QA y su publicación en GitHub fueron reportadas por Edwin, sin verificación independiente de esos tres elementos en esta consolidación.

El refinamiento excluye globalmente las firmas 942260, 942340, 942431 y 942432. La firma 942440 permanece activa según la configuración observada y la propuesta de Mauricio. Los casos probados no demuestran cobertura SQLi integral ni eliminación de todos los falsos positivos. El certificado TLS es autofirmado; el costo real no está cuantificado. P2000 permanece autorizado. No se acredita comparación integral V1/V2 posterior a R3, revisión final IAM ni regresión integral de aislamiento.

Los registros de terminal, configuraciones, logs, respaldos y manifiestos sustentan las actividades desde QA Gateway; las capturas de Mauricio y Edwin se atribuyen a sus respectivos autores. La captura P900 de Edwin es histórica (03/12/2026). La publicación inicial R3 no constituye verificación remota de R4. El cierre individual se limita al alcance ejecutado y demostrado, sin anticipar la aceptación grupal.

---

ESIT | WAF Shield Cloud | SN-2 | Fase 4 — Cierre individual

David Guzmán — Ingeniero de Infraestructura Jr.
