# Arquitectura final — WAF Shield Cloud

## Fase 4 — Cierre y entrega

| Campo | Registro |
|---|---|
| Institución | ESIT |
| Proyecto | WAF Shield Cloud |
| Equipo | SN-2 |
| Responsable | David Guzmán |
| Rol | Ingeniero de Infraestructura Jr. |
| Plataforma | Google Cloud Platform |
| Actualización | 04/12/2026 |
| Estado | Infraestructura implementada, cierre formal pendiente |

## 1. Objetivo

Documentar la arquitectura de seguridad perimetral implementada en Google Cloud, incluyendo la separación de ambientes V1 y V2, la protección mediante Cloud Armor, el control de acceso por IP, la conectividad HTTPS y la trazabilidad de las solicitudes.

## 2. Componentes de infraestructura

| Componente | Recurso o tecnología | Función |
|---|---|---|
| Balanceador | External Application Load Balancer | Recepción y distribución del tráfico |
| HTTPS Proxy | waf-shield-https-proxy | Terminación TLS |
| Certificado | waf-shield-ssl-cert-f4 | Cifrado HTTPS |
| URL Map | waf-shield-url-map | Selección del backend |
| Backend V1 | waf-shield-backend | Ruta predeterminada |
| Backend V2 | waf-shield-backend-v2 | Entorno de validación |
| WAF V1 | waf-shield-policy | Protección del ambiente V1 |
| WAF V2 | waf-shield-policy-v2 | Protección y acceso restringido |
| NEG V2 | waf-shield-neg-v2 | Integración serverless |
| Aplicación | waf-shield-app | Servicio Cloud Run |
| Artifact Registry | waf-shield-repo | Almacenamiento de imágenes |
| Cloud Logging | Registros del balanceador | Auditoría y trazabilidad |

## 3. Flujo de tráfico

1. El cliente establece una conexión HTTPS con el balanceador externo.
2. El HTTPS Proxy realiza la terminación TLS.
3. El URL Map determina el backend correspondiente.
4. Cloud Armor evalúa la solicitud según la política asociada al backend.
5. Las solicitudes permitidas continúan hacia Cloud Run mediante la integración serverless.
6. Las solicitudes rechazadas por Cloud Armor reciben HTTP 403.
7. Cloud Logging registra los resultados de las solicitudes.

## 4. Separación de ambientes

| Característica | V1 | V2 |
|---|---|---|
| Enrutamiento | Predeterminado | Host v2-test |
| Política | waf-shield-policy | waf-shield-policy-v2 |
| Regla predeterminada | ALLOW | DENY |
| Protección SQLi | Configurada con tres exclusiones | Configurada sin exclusiones explícitas |
| Protección XSS | Configurada | Configurada |
| Acceso por IP | Sin el modelo restrictivo de V2 | Autorizaciones específicas |
| Cloud Run | Revisión V1 | Revisión V2 mediante tag |

La separación permite realizar validaciones controladas sobre V2 sin promover automáticamente esta revisión como destino predeterminado del servicio.

## 5. Configuración de Cloud Armor V2

Último estado verificado el 04/12/2026:

| Prioridad | Control | Acción | Estado |
|---:|---|---|---|
| 900 | Protección XSS | DENY 403 | Activa |
| 1000 | Protección SQLi | DENY 403 | Activa |
| 1100 | Protección XSS | DENY 403 | Activa |
| 2000 | Autorización temporal de QA | ALLOW | Activa, retiro pendiente |
| 2147483647 | Regla predeterminada | DENY 403 | Activa |

Las cinco reglas se encontraban configuradas con preview desactivado.

La política utiliza JSON parsing STANDARD.

Las autorizaciones temporales P2100 utilizadas durante las pruebas individuales fueron retiradas.

La autorización P2000 se mantiene pendiente de retiro coordinado con QA.

## 6. Protección SQL Injection y XSS

La política V2 utiliza las reglas preconfiguradas:

- sqli-v33-stable
- xss-v33-stable

Durante el diagnóstico histórico de R-05 se identificaron tres firmas SQLi previamente excluidas en V1:

- owasp-crs-v030301-id942260-sqli
- owasp-crs-v030301-id942340-sqli
- owasp-crs-v030301-id942431-sqli

Estas exclusiones no se incorporaron a V2 durante mi validación individual.

La reproducción individual de una solicitud legítima a /comments obtuvo HTTP 201 sin aplicar dichas exclusiones.

Este resultado no sustituye la validación formal de QA ni demuestra que todos los posibles falsos positivos estén resueltos.

## 7. Cloud Run y control de acceso directo

| Parámetro | Configuración verificada |
|---|---|
| Servicio | waf-shield-app |
| Región | us-central1 |
| Revisión V1 | waf-shield-app-00001-xpf |
| Revisión V2 | waf-shield-app-00002-vxt |
| Tráfico predeterminado | 100% hacia V1 |
| Tag de validación | v2-test |
| Ingress | internal-and-cloud-load-balancing |
| Estado de revisión V2 | Ready |

La configuración de ingress restringe el acceso externo directo al servicio y permite el tráfico procedente del balanceador de carga autorizado.

La revisión V2 permanece disponible mediante su tag sin sustituir el destino predeterminado V1.

## 8. Integridad de la aplicación desplegada

La aplicación fue desarrollada por Jhony utilizando Node.js y Express.

Como parte de mis responsabilidades de infraestructura, realicé una comparación entre el código fuente proporcionado y la imagen almacenada en Artifact Registry.

Resultados:

- Revisión V2 en estado Ready.
- Digest de la imagen identificado.
- Siete archivos del código fuente comparados.
- Siete coincidencias exactas.
- Cero diferencias en los archivos comparados.
- Seis pruebas automatizadas de aplicación aprobadas.

Los resultados respaldan la correspondencia de los archivos comparados, pero no constituyen una certificación completa de la procedencia de compilación de la imagen.

Las pruebas de aplicación no sustituyen las pruebas del WAF.

## 9. Validaciones de infraestructura

| Prueba | HTTP | Prioridad | Resultado |
|---|---:|---:|---|
| Healthcheck autorizado | 200 | 2100 | PASS |
| Comentario legítimo individual | 201 | 2100 | PASS |
| Acceso después del retiro P2100 | 403 | 2147483647 | PASS |
| XSS durante pruebas de Jhony | 403 | 900 | Bloqueo confirmado |
| Solicitudes bloqueadas por SQLi | 403 | 1000 | Bloqueo registrado |

Los resultados fueron correlacionados con registros de Cloud Logging.

La naturaleza legítima o maliciosa de algunas solicitudes históricas bloqueadas por SQLi continúa pendiente de confirmación.

## 10. Seguridad y observabilidad

Controles implementados o verificados:

- Comunicación HTTPS.
- Certificado SSL/TLS autofirmado.
- Protección perimetral mediante Cloud Armor.
- Separación de backends V1 y V2.
- Control de acceso temporal por IP.
- Default DENY en V2.
- Restricción de ingreso directo externo a Cloud Run.
- Registro de solicitudes mediante Cloud Logging.
- Respaldos de configuración.
- Verificación de integridad mediante SHA256.

El backend V2 utiliza una tasa de muestreo de logging de 1.0.

El impacto económico del registro completo no fue cuantificado mediante información de facturación.

## 11. Mis aportes individuales

Como Ingeniero de Infraestructura Jr., participé en:

- Verificación de la configuración de Google Cloud.
- Revisión y complemento de scripts de infraestructura.
- Implementación autorizada de controles WAF V2.
- Gestión de autorizaciones temporales por IP.
- Validación de conectividad HTTPS.
- Verificación de rutas y backends.
- Diagnóstico histórico de bloqueos SQLi.
- Reproducción individual de R-05.
- Correlación de solicitudes con Cloud Logging.
- Comparación del código fuente con la imagen desplegada.
- Consolidación de respaldos y evidencias.
- Generación y verificación de manifiestos SHA256.
- Documentación y publicación de mis aportes individuales.

## 12. Participación colaborativa

| Integrante | Participación |
|---|---|
| David Guzmán | Infraestructura, revisión, ejecución autorizada y documentación |
| Mauricio Martínez | Desarrollo de scripts originales y propuesta de refinamiento WAF |
| Jhony | Desarrollo de aplicación y pruebas funcionales |
| Edwin | Validación formal de QA y coordinación de R-05 |

Los resultados colaborativos se identifican como tales y no se presentan como aportes exclusivamente individuales.

## 13. Estado de cumplimiento

| Estado | Controles | Porcentaje |
|---|---:|---:|
| PASS | 27 | 79.41% |
| PARCIAL | 2 | 5.88% |
| PENDIENTE | 5 | 14.71% |
| TOTAL | 34 | 100% |

## 14. Pendientes de cierre

- Comparación final independiente de V1.
- Revisión final de permisos IAM.
- Validación formal de QA.
- Retiro autorizado de P2000.
- Cierre definitivo de R-05.
- Consolidación final de evidencias.
- Verificación de integridad de archivos publicados.

## 15. Limitaciones

- El certificado SSL/TLS es autofirmado y requiere confianza explícita del cliente.
- V2 continúa como entorno de validación mediante tag.
- Las pruebas individuales no equivalen a una aprobación formal de QA.
- No se ha demostrado la necesidad de aplicar exclusiones SQLi globales en V2.
- La revisión de permisos IAM permanece pendiente.
- No se dispone de una evaluación completa de costos.
- El estado documentado corresponde a la última configuración verificada, no a una consulta en tiempo real.

## 16. Documentación relacionada

- [README principal](../README.md)
- [Información individual](../info.txt)
- [Bitácora individual R3](WAF-Shield-Cloud-SN2-Fase4-Bitacora-David-Guzman.docx)
- [Tarjeta Kanban](../kanban/Tarjeta-Kanban-David-Guzman-Fase4.md)
- [Configuración WAF V2](../configuraciones/01-estado-waf-v2-20261204.json)
- [Evidencias técnicas](../evidencias/)
- [Scripts revisados](../scripts/)
- [Matriz de validaciones](../validaciones/01-matriz-validaciones-infraestructura.csv)

---

ESIT — WAF Shield Cloud — SN-2

David Guzmán

Ingeniero de Infraestructura Jr.

Fase 4 — Cierre y entrega final
