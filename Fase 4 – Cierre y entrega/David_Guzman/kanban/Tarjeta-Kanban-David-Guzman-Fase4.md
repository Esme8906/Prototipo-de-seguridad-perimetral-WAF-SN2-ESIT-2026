# Tarjeta Kanban — Fase 4

## Refinamiento WAF, control de IP V2 y arquitectura final

| Campo | Registro |
|---|---|
| Proyecto | WAF Shield Cloud |
| Equipo | SN-2 — ESIT |
| Responsable | David Guzmán |
| Rol | Ingeniero de Infraestructura Jr. |
| Entrega interna | 03/12/2026 |
| Entrega final | 06/12/2026 |
| Actualización | 04/12/2026 |
| Estado | En proceso de cierre |

## 1. Objetivo

Consolidar, validar y documentar la infraestructura de seguridad perimetral WAF V2, garantizando el control de acceso, la conectividad HTTPS, la trazabilidad de las pruebas y la integridad de los entregables.

## 2. Avance de infraestructura

| Estado | Controles | Porcentaje |
|---|---:|---:|
| PASS | 27 | 79.41% |
| PARCIAL | 2 | 5.88% |
| PENDIENTE | 5 | 14.71% |
| TOTAL | 34 | 100% |

## 3. Tablero Kanban

| Completado | En proceso | Pendiente |
|---|---|---|
| Revisión de scripts de Mauricio | Diagnóstico histórico SQLi | Comparación final V1 |
| 52 pruebas simuladas y de portabilidad | Validación R-05 | Revisión final IAM |
| Implementación P900 y P2000 | Consolidación de capturas | QA formal con Edwin |
| Validación HTTPS y enrutamiento | Documentación de arquitectura final | Retiro autorizado P2000 |
| Gestión y retiro de accesos P2100 | Verificación remota de entregables | Cierre definitivo R-05 |
| Validación HTTP 200, 201 y 403 | | |
| Comparación de siete archivos de Jhony con la imagen Cloud Run | | |
| Consolidación e integridad R3 | | |
| Publicación inicial GitHub | | |

## 4. Criterios de aceptación

- [x] Conectividad HTTPS verificada.
- [x] Enrutamiento hacia el backend V2 verificado.
- [x] Reglas WAF V2 documentadas.
- [x] Accesos temporales P2100 retirados.
- [x] Default DENY confirmado mediante HTTP 403.
- [x] Solicitud legítima individual con HTTP 201.
- [x] Correlación de resultados con Cloud Logging.
- [x] Integridad local del paquete R3 mediante SHA256.
- [x] Publicación inicial de aportes en GitHub.
- [ ] Validación formal de QA.
- [ ] Revisión final de IAM.
- [ ] Retiro autorizado de P2000.
- [ ] Comparación final independiente de V1.
- [ ] Cierre definitivo de R-05.
- [ ] Verificación final de integridad remota.

## 5. Evidencias y entregables

- [README principal](../README.md)
- [Información individual](../info.txt)
- [Bitácora individual R3](../documentacion/WAF-Shield-Cloud-SN2-Fase4-Bitacora-David-Guzman.docx)
- [Configuración WAF V2](../configuraciones/01-estado-waf-v2-20261204.json)
- [Validaciones individuales](../evidencias/03-validaciones-individuales-david.json)
- [Scripts revisados](../scripts/)
- [Matriz de validaciones](../validaciones/01-matriz-validaciones-infraestructura.csv)

## 6. Coordinación y limitaciones

Los scripts originales corresponden a Mauricio; la aplicación y sus pruebas funcionales corresponden a Jhony; la aprobación formal de QA corresponde a Edwin.

Mi aporte comprende infraestructura, revisión técnica, ejecución autorizada, verificación y documentación.

La reproducción individual de R-05 no demuestra por sí sola el cierre formal ni justifica aplicar excepciones SQLi globales.

El certificado HTTPS es autofirmado.

La consolidación local R3 no equivale al cierre integral de Fase 4.

---

ESIT | WAF Shield Cloud | SN-2 | Fase 4

David Guzmán — Ingeniero de Infraestructura Jr.

