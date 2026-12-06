# WAF Shield Cloud — Fase 4: Cierre y entrega final

## Información general

| Campo | Descripción |
|---|---|
| Proyecto | WAF Shield Cloud – Implementación de Seguridad Perimetral para Aplicaciones en la Nube |
| Equipo | SN-2 |
| Institución | ESIT |
| Integrante | David Guzmán |
| Rol | Ingeniero de Infraestructura Jr. |
| Fase | 4 – Cierre y entrega final |
| Versión | R4-FINAL-QA |
| Corte de información | 5 de diciembre de 2026 |

## Objetivo de mi participación

Mi participación durante la Fase 4 estuvo orientada a consolidar la infraestructura del prototipo, verificar la conectividad segura, implementar los ajustes de seguridad acordados con el equipo y documentar la arquitectura final y los resultados técnicos obtenidos.

## Principales aportes realizados

- Verificación de la arquitectura de infraestructura en Google Cloud Platform.
- Validación de conectividad HTTPS y certificados TLS.
- Verificación de la relación entre la aplicación, Artifact Registry, Cloud Run y la revisión asociada a v2-test.
- Configuración y validación del control de acceso mediante Cloud Armor.
- Implementación de los ajustes de refinamiento R05 desarrollados en coordinación con el responsable de seguridad.
- Implementación de QA Gateway como entorno controlado de validación.
- Configuración de acceso mediante IAP y OS Login.
- Configuración de restricciones de ingreso y egreso de QA Gateway.
- Instalación y validación de herramientas de mantenimiento y automatización de pruebas.
- Ejecución de pruebas técnicas de conectividad, acceso autorizado, solicitudes legítimas y bloqueo de solicitudes maliciosas.
- Correlación de resultados técnicos mediante Cloud Logging.
- Consolidación de la arquitectura, bitácora, tarjeta Kanban y matriz de validaciones.
- Recuperación y organización de evidencias técnicas con mecanismos de integridad SHA256.

## Resultados técnicos

| Validación | Resultado documentado |
|---|---|
| Conectividad HTTPS | Satisfactoria |
| Acceso autorizado desde QA Gateway | Satisfactorio |
| Solicitud legítima de comentario | HTTP 201 |
| Bloqueo SQLi | HTTP 403 |
| Bloqueo XSS | HTTP 403 |
| Refinamiento R05 | Cuatro exclusiones implementadas en P1000 |
| Acceso no autorizado | HTTP 403 en las pruebas documentadas |
| Validación formal QA | Cierre comunicado por el responsable de QA |
| Caso borde R05 asociado a 942440 | Limitación residual documentada |

Los resultados corresponden a las pruebas realizadas durante el proyecto y no representan una certificación integral de seguridad.

## Organización de la entrega

| Directorio | Contenido |
|---|---|
| documentacion/ | Bitácora individual final |
| kanban/ | Tarjeta Kanban final en formatos Markdown y PNG |
| arquitectura/ | Arquitectura técnica y diagrama de infraestructura |
| validacion/ | Matriz y resumen de validaciones |
| evidencias/ | Capturas seleccionadas para publicación e índice documental |

El documento de arquitectura FINAL-QA prevalece sobre el diagrama gráfico anterior para interpretar el estado final de las validaciones.

Los scripts de infraestructura publicados previamente en la entrega R3 se mantienen como antecedentes de implementación.

## Participación colaborativa

La implementación y validación del prototipo fue un trabajo conjunto del equipo SN-2.

- David Guzmán: infraestructura, implementación de ajustes acordados, conectividad, QA Gateway y documentación técnica individual.
- Mauricio Martínez: refinamiento de seguridad, desarrollo de scripts y validaciones asociadas al ajuste R05.
- Edwin Gómez: validación formal QA y consolidación de sus resultados.
- Jhony: desarrollo de la aplicación y validaciones funcionales correspondientes.

Las contribuciones de otros integrantes se reconocen como trabajo colaborativo y no se presentan como actividades de autoría individual.

## Alcance y limitaciones

- El certificado TLS utilizado corresponde al entorno del prototipo.
- El refinamiento R05 no implica la eliminación de todos los posibles falsos positivos.
- El caso borde asociado a la firma 942440 permanece documentado.
- El cierre formal QA fue comunicado por su responsable. No todas las pruebas reportadas cuentan con evidencia contemporánea corroborada independientemente en mi entrega.
- Los registros técnicos originales y las evidencias privadas se conservan fuera del repositorio público.
- La consolidación documental incluye verificaciones de integridad de las fuentes recuperadas, sin constituir una auditoría exhaustiva de todos los manifiestos históricos.
- El cierre individual no implica la ejecución de actividades pendientes correspondientes a otros integrantes.

## Integridad documental

El archivo SHA256SUMS-FINAL contiene los hashes de los archivos seleccionados para esta entrega.

Para verificar su integridad desde el directorio raíz de la entrega:

`sha256sum -c SHA256SUMS-FINAL`

## Cierre individual

Con esta entrega consolido las actividades de infraestructura ejecutadas durante la Fase 4, los resultados técnicos obtenidos, las evidencias disponibles y las limitaciones identificadas.

**Estado: cierre documental individual de las actividades ejecutadas.**

David Guzmán  
Ingeniero de Infraestructura Jr.  
Equipo SN-2 — ESIT 2026
