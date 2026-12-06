# Arquitectura final — WAF Shield Cloud

## Fase 4 — Cierre y entrega — R4-FINAL-QA

| Campo | Registro |
|---|---|
| Institución | ESIT |
| Proyecto | WAF Shield Cloud |
| Equipo | SN-2 |
| Responsable | David Guzmán |
| Rol | Ingeniero de Infraestructura Jr. |
| Plataforma | Google Cloud Platform |
| Fecha de corte | 05/12/2026 |
| Estado | Cierre individual del alcance de infraestructura ejecutado |

## 1. Objetivo

Documentar la arquitectura implementada de seguridad perimetral, la separación V1/V2, el acceso controlado de QA, HTTPS, Cloud Armor y la trazabilidad de las validaciones del prototipo académico.

## 2. Componentes de infraestructura

| Componente | Recurso o tecnología | Función |
|---|---|---|
| Balanceador externo | External Application Load Balancer | Entrada HTTPS |
| HTTPS Proxy | waf-shield-https-proxy | Terminación TLS |
| Certificado | waf-shield-ssl-cert-f4 | TLS autofirmado |
| URL Map | waf-shield-url-map | Selección por host |
| Backend V1 | waf-shield-backend | Ruta predeterminada |
| Backend V2 | waf-shield-backend-v2 | Validación restringida |
| WAF V1 | waf-shield-policy | Protección V1 |
| WAF V2 | waf-shield-policy-v2 | Protección y control IP |
| NEG V2 | waf-shield-neg-v2 | Integración serverless con tag v2-test |
| Cloud Run | waf-shield-app | Aplicación Node.js/Express |
| Artifact Registry | waf-shield-repo | Imágenes de aplicación |
| Compute Engine | waf-shield-qa-gateway | Estación QA sin escritorio gráfico |
| VPC | waf-shield-qa-vpc | Red dedicada de QA |
| IAP y OS Login | SSH TCP/22 | Acceso autorizado del equipo |
| Cloud Logging | Registros del balanceador | Trazabilidad |

## 3. Flujo de tráfico

1. El cliente conecta por HTTPS al balanceador externo (34.160.56.213).
2. El proxy termina TLS y el URL Map selecciona el backend según el host.
3. Cloud Armor evalúa la política asociada al backend antes de permitir el acceso a Cloud Run mediante el NEG serverless.
4. Las solicitudes rechazadas por Cloud Armor reciben HTTP 403; las permitidas reciben la respuesta de la aplicación.
5. El equipo QA accede a la VM mediante IAP y OS Login. Desde ella realiza solicitudes HTTPS al balanceador utilizando el host v2-test.waf-shield.test y confianza explícita en el certificado.
6. Cloud Logging registra las decisiones del balanceador y del WAF. Artifact Registry suministra la imagen de despliegue, no forma parte del recorrido HTTP.

## 4. Separación de ambientes

| Característica | V1 | V2 |
|---|---|---|
| Ruta | Predeterminada | v2-test.waf-shield.test |
| Política | waf-shield-policy | waf-shield-policy-v2 |
| Default | ALLOW | DENY 403 |
| SQLi | Tres exclusiones observadas antes de R3 | Cuatro exclusiones R-05 R3 |
| XSS | Configurada | Configurada |
| Acceso IP | Sin lista restrictiva V2 | P2000 y P2050 |
| Cloud Run | Revisión predeterminada | Revisión etiquetada v2-test |

V2 no sustituye el destino predeterminado V1. El estado de V1 corresponde a la comparación previa a R3; no se afirma una comparación integral posterior.

## 5. Configuración de Cloud Armor V2

Estado observado después de la implementación autorizada del 05/12/2026:

| Prioridad | Control | Acción |
|---:|---|---|
| 900 | XSS | DENY 403 |
| 1000 | SQLi R-05 R3 | DENY 403 |
| 1100 | XSS | DENY 403 |
| 2000 | IP autorizada de Edwin | ALLOW |
| 2050 | IP estática QA Gateway | ALLOW |
| 2147483647 | Regla predeterminada | DENY 403 |

Las seis reglas se observaron con preview desactivado. JSON parsing STANDARD según configuración previa. Las reglas de menor número se evalúan primero; las autorizaciones IP no evitan los bloqueos de las reglas anteriores. P2100 fue retirada tras las pruebas temporales. P2000 y P2050 se conservan para QA.

## 6. Protección SQL Injection y XSS

Se utilizan reglas preconfiguradas sqli-v33-stable y xss-v33-stable. Implementé el script R3 desarrollado por Mauricio, con respaldo previo de la política y verificación posterior de P1000. Las exclusiones son:

- owasp-crs-v030301-id942260-sqli
- owasp-crs-v030301-id942340-sqli
- owasp-crs-v030301-id942431-sqli
- owasp-crs-v030301-id942432-sqli

Las exclusiones tienen alcance global dentro de P1000, no únicamente en /comments. No se desactivó el conjunto SQLi. Mauricio comprobó después del cambio una consulta habitual HTTP 201, una prueba SQLi HTTP 403 (942180) y un caso borde HTTP 403 (942440). Se conserva 942440 conforme a su propuesta preventiva. Estos resultados no garantizan ausencia de falsos positivos ni cobertura integral.

## 7. Cloud Run y control de acceso directo

| Parámetro | Configuración verificada |
|---|---|
| Servicio | waf-shield-app |
| Región | us-central1 |
| Revisión V1 | waf-shield-app-00001-xpf |
| Revisión V2 | waf-shield-app-00002-vxt |
| Tráfico predeterminado | 100% V1 |
| Tag V2 | v2-test |
| Ingress | internal-and-cloud-load-balancing |
| Revisión V2 | Ready |

El ingress restringe el acceso externo directo. No implica aislamiento absoluto de todos los orígenes internos. La VM QA tiene restricciones de egreso adicionales.

## 8. Integridad de la aplicación desplegada

Jhony desarrolló la aplicación Node.js/Express. Verifiqué siete archivos coincidentes entre su código y la imagen desplegada; ejecuté seis pruebas automatizadas de aplicación con resultado satisfactorio. La imagen identificada corresponde al digest sha256:17c786598ffcfb5eb413a202dd862841acb6734603f51a14a67ba8348a2f8f19. La comparación no acredita por sí sola la procedencia completa de compilación.

## 9. Validaciones de infraestructura

| Autor | Prueba | HTTP | Regla / resultado |
|---|---|---:|---|
| David | Healthcheck temporal | 200 | P2100 |
| David | Comentario legítimo temporal | 201 | P2100 |
| David | Acceso tras retirar P2100 | 403 | Default DENY |
| David | QA Gateway antes de autorización | 403 | Default DENY |
| David | Healthcheck desde Gateway | 200 | P2050 |
| David | Comentario legítimo desde Gateway, antes de R3 | 201 | P2050 |
| David | SQLi desde Gateway, antes de R3 | 403 | P1000 / 942180 |
| David | XSS desde Gateway, antes de R3 | 403 | P900 / 941320 |
| Mauricio | Comentario habitual posterior a R3 | 201 | Respuesta de aplicación |
| Mauricio | Regresión SQLi posterior a R3 | 403 | P1000 / 942180 |
| Mauricio | Caso borde posterior a R3 | 403 | P1000 / 942440 |

| Edwin | Comentario legítimo posterior a R3 | 201 | Captura E17-02 |
| Edwin | SQLi posterior a R3 | 403 | P1000; captura E4-EG-QA-03 |
| Edwin | XSS posterior a R3 | 403 | P900; resultado comunicado |

Edwin confirmó las cuatro exclusiones P1000 y el cierre de sus validaciones QA el 05/12/2026. La captura E4-EG-QA-04 corresponde al 03/12 y es histórica; no acredita por sí sola la reprueba XSS posterior. La matriz QA y publicación en GitHub fueron comunicadas por Edwin, sin verificación independiente.

Los bloqueos de David y Mauricio indicados se correlacionaron con Cloud Logging. Las pruebas posteriores a R3 de Mauricio no se atribuyen a David.

## 10. Seguridad y observabilidad

### QA Gateway

VM Debian 12 en us-central1-a, IP estática 35.254.100.4, red waf-shield-qa-vpc. Configuré acceso SSH mediante IAP y OS Login. Las reglas de firewall permiten ingreso TCP/22 desde 35.235.240.0/20 y deniegan el resto del ingreso IPv4; permiten egreso TCP/443 al balanceador 34.160.56.213/32 y deniegan el resto del egreso IPv4 sujeto a firewall. Se verificaron bloqueos de conectividad externa seleccionados; no se certifica aislamiento universal (servicios de plataforma, DNS e IPv6 no cubiertos integralmente).

Instalé 31 paquetes adicionales en dos lotes (12 y 19), con verificación de integridad y autenticidad de paquetes Debian. Se validaron herramientas de mantenimiento y automatización, incluyendo HTTPie, pytest, ShellCheck y Bats. La VM permanece disponible para el equipo.

### Observabilidad y controles

HTTPS con certificado autofirmado y confianza explícita; respaldos de configuración y manifiestos SHA256; logging V2 con muestreo 1.0 según configuración verificada. El costo efectivo no se cuantificó mediante facturación.

## 11. Mis aportes individuales

Como Ingeniero de Infraestructura Jr., verifiqué rutas y backends, renové el certificado TLS, revisé scripts, ejecuté cambios autorizados de Cloud Armor, gestioné y retiré accesos P2100, verifiqué la imagen Cloud Run, implementé QA Gateway y sus controles de red y acceso, instalé herramientas, ejecuté pruebas individuales, implementé R-05 R3 de Mauricio y consolidé respaldos, registros y documentación de infraestructura.

## 12. Participación colaborativa

| Integrante | Aporte o responsabilidad |
|---|---|
| David Guzmán | Infraestructura, ejecución autorizada, verificación y documentación |
| Mauricio Martínez | Scripts originales, diseño R-05 y pruebas posteriores al refinamiento |
| Jhony | Desarrollo de aplicación V2 y pruebas funcionales |
| Edwin | Validación formal QA finalizada según su confirmación del 05/12 |
| Julissa | Coordinación y consolidación grupal |

## 13. Estado de cumplimiento

Concluí el alcance de implementación individual ejecutado y documenté los resultados demostrados. La infraestructura permite pruebas controladas de V2; se verificaron respuestas HTTP 200, 201 y 403 en los casos descritos. Edwin confirmó el cierre de sus validaciones QA; esto no equivale a certificación integral de seguridad. Los controles cuantitativos se detallan en la matriz de validaciones.

## 14. Condiciones de entrega

El prototipo conserva V1 como ruta predeterminada y V2 como entorno restringido de validación. P2000 y P2050 permanecen activas para QA. Se entregan respaldos y registros de los cambios ejecutados; no se acredita una restauración ensayada. La revisión integral posterior de IAM y de ambas políticas no forma parte de los resultados demostrados. No se requieren nuevos cambios cloud para documentar este cierre individual.

## 15. Limitaciones

- TLS autofirmado, no certificado de confianza pública.
- Exclusiones SQLi globales en P1000 y caso borde residual 942440.
- Validaciones acotadas a los casos ejecutados, no certificación integral de seguridad.
- Costos efectivos no cuantificados; QA Gateway activo puede generar cargos.
- Estado basado en registros del 05/12/2026, no en consulta en tiempo real.
- Desde la creación de QA Gateway, los aportes propios recientes se sustentan en registros técnicos, no en nuevas capturas propias de ejecución. Las evidencias de Mauricio y Edwin conservan su autoría.

## 16. Documentación relacionada

El diagrama R4-FINAL se conserva sin cambios: representa la topología, no el cierre QA actualizado. Cloud Armor es una política asociada al backend, no un dispositivo en línea independiente. El caso borde 403 marcado en verde representa un resultado observado, no la resolución del falso positivo.

- E17: `../evidencias/06-validaciones-colaborativas/Edwin-Gomez/` (cuatro capturas y confirmación escrita).

- [Bitácora individual R4-FINAL-QA](../documentacion/WAF-Shield-Cloud-SN2-Fase4-Bitacora-David-Guzman-R4-FINAL-QA.docx)
- [Kanban R4-FINAL-QA](../kanban/Tarjeta-Kanban-David-Guzman-Fase4-R4-FINAL-QA.md)
- Evidencias técnicas: grupos E11–E17 de la bitácora; registros de infraestructura, Gateway y refinamiento colaborativo.
- Matriz de validaciones y scripts: componentes de la entrega individual consolidada.

---

ESIT — WAF Shield Cloud — SN-2  
David Guzmán — Ingeniero de Infraestructura Jr.  
Fase 4 — Cierre y entrega final
