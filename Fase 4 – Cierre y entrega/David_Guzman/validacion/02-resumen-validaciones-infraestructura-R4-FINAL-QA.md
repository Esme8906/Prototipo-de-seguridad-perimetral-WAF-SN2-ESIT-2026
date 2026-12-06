# Resumen de validaciones de infraestructura — R4-FINAL-QA

**Proyecto:** WAF Shield Cloud — SN-2 | Fase 4  
**Responsable:** David Guzmán — Ingeniero de Infraestructura Jr.  
**Fecha de corte:** 5 de diciembre de 2026

## 1. Objetivo y alcance

Consolido mis aportes ejecutados de infraestructura y las validaciones colaborativas registradas en la matriz R4-FINAL-QA. Este documento es un cierre documental individual, no una aprobación formal de QA ni una certificación integral de seguridad.

## 2. Resultados consolidados

| Estado | Registros | Proporción |
|---|---:|---:|
| PASS | 54 | 88.52% |
| PARCIAL | 4 | 6.56% |
| PENDIENTE | 3 | 4.92% |
| Total | 61 | 100% |

La matriz conserva INF01–INF34 y agrega INF35–INF61. Los porcentajes están redondeados; representan registros, no cobertura de seguridad. R3 contenía 27 PASS, 2 PARCIAL y 5 PENDIENTE de 34 registros; los denominadores son diferentes.

## 3. Mis aportes ejecutados

- Verifiqué HTTPS, la restricción de ingreso de Cloud Run y la identidad de siete archivos funcionales de la imagen V2; registré seis pruebas unitarias exitosas (INF07–08, INF22, INF28–29).
- Gestioné el acceso temporal y su retiro, con confirmación de default DENY (INF13–16, INF30–33).
- Implementé QA Gateway Debian 12 con IP estática, acceso IAP/OS Login y reglas IPv4 de entrada y salida; comprobé restricciones específicas, no aislamiento exhaustivo (INF35–42).
- Antes de R3, comprobé healthcheck 200, comentario legítimo 201, SQLi 403 y XSS 403 desde QA Gateway, correlacionados con registros WAF (INF43–46).
- Instalé 12 y 19 paquetes mediante lotes offline con autenticidad verificada; validé HTTPie, Pytest, ShellCheck y Bats (INF47–52).
- Respaldé la configuración y ejecuté el refinamiento R3 diseñado por Mauricio; confirmé cuatro exclusiones SQLi en P1000, deny403 y preview false (INF53–54). No ensayé la restauración.
- Consolidé los documentos R4-FINAL con controles de integridad; verifiqué la bitácora FINAL-QA y el Markdown Kanban FINAL-QA. Los nuevos manifiestos de Kanban y arquitectura quedan pendientes de confirmación local (INF59–61).

## 4. Validación colaborativa posterior a R3

Mauricio Martínez ejecutó las siguientes pruebas el 5 de diciembre; no son pruebas propias de David.

| ID | Prueba | Resultado |
|---|---|---|
| INF55 | Caso borde legítimo | 403, P1000, firma 942440; 19:46:36 UTC |
| INF56 | Regresión SQLi | 403, P1000, firma 942180; 19:47:39 UTC |
| INF57 | Consulta legítima | 201; 19:50:43 UTC; sin correlación Cloud Logging aportada |

Mauricio diseñó el refinamiento; David lo implementó. Jhony es responsable del desarrollo de la aplicación. Edwin Gómez confirmó el cierre de sus validaciones QA el 05/12 (INF25). Las capturas E17 corroboran cuatro exclusiones, comentario 201 y SQLi 403 P1000. XSS 403 P900 posterior a R3, matriz QA y publicación GitHub fueron comunicados por Edwin; la captura P900 del 03/12 es histórica. La implementación de R-05 está registrada como exitosa, pero no se declara eliminado el falso positivo residual. Las exclusiones de P1000 no se limitan a /comments.

## 5. Registros con limitaciones y condiciones de entrega

| ID | Estado | Validación | Resultado registrado |
|---|---|---|---|
| INF12 | PARCIAL | Proteccion SQLi P1000 | 2 bloqueos registrados |
| INF21 | PARCIAL | Comparacion final independiente | V1 comparada antes de R3: diff 0; comparacion posterior no ejecutada |
| INF23 | PENDIENTE | Revision permisos temporales | Por ejecutar |
| INF26 | PENDIENTE | Retiro P2000 | P2000 conservada; retiro no ejecutado |
| INF27 | PARCIAL | Cierre falso positivo | Mauricio y Edwin: comentario legítimo 201; cierre QA comunicado; caso borde 403 firma 942440 persiste |
| INF55 | PARCIAL | Caso borde posterior R3 | HTTP 403 P1000 firma 942440; 19:46:36 UTC |
| INF58 | PENDIENTE | Regresion integral de aislamiento | No ejecutada tras autorizacion P2050 y R3 |

## 6. Interpretación y límites

Los resultados históricos no representan una consulta en tiempo real. La comparación de V1 previa a R3 no sustituye una comparación posterior. P2000 permanece autorizado para QA según el corte documentado. Las pruebas específicas de salida IPv4 no acreditan aislamiento completo de DNS, IPv6 ni separación por host en el balanceador compartido. El certificado autofirmado se verificó mediante confianza explícita. La integridad SHA256 no demuestra por sí sola seguridad ni autenticidad del contenido. Se conservan las observaciones gráficas de arquitectura (INF61).

## 7. Trazabilidad y cierre individual

Fuente primaria de este resumen: `01-matriz-validaciones-infraestructura-R4-FINAL-QA.csv`. Las referencias DG61, DG62B, DG62C, DG55D.05 y DG63 identifican sesiones de trabajo; su vinculación con archivos de evidencia se consolida en DG63.06. No se efectuaron nuevas pruebas ni cambios en GCP para elaborar este resumen. Los registros parciales y pendientes se mantienen explícitos y no se convierten en PASS por el cierre individual.
