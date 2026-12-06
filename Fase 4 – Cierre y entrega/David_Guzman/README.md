# WAF Shield Cloud – Implementación de Seguridad Perimetral para Aplicaciones en la Nube

## 1. Información general

| Campo | Descripción |
|---|---|
| Institución | ESIT |
| Proyecto | WAF Shield Cloud |
| Equipo | SN-2 |
| Integrante | David Guzmán |
| Rol | Ingeniero de Infraestructura Jr. |
| Fase | 4 – Cierre y entrega final |
| Tutor | Carlos G. Rodríguez |
| Versión | R4-FINAL-QA |
| Fecha de cierre | 5 de diciembre de 2026 |
| Estado | Entrega individual completada |

## 2. Descripción del proyecto

WAF Shield Cloud es un prototipo de seguridad perimetral orientado a la protección de aplicaciones web desplegadas en Google Cloud Platform, mediante la implementación de un Web Application Firewall (WAF), mecanismos de control de acceso, conectividad segura y monitoreo de eventos.

El proyecto permite evaluar el comportamiento de solicitudes legítimas y maliciosas, aplicando controles de seguridad basados en reglas OWASP CRS y utilizando Cloud Logging para la identificación y correlación de eventos.

## 3. Objetivo de mi participación

Como Ingeniero de Infraestructura Jr., mi responsabilidad consistió en implementar, configurar, mantener y validar los componentes de infraestructura necesarios para el funcionamiento del prototipo, garantizando la conectividad entre sus servicios y documentando los resultados técnicos obtenidos.

Durante la Fase 4, concentré mis actividades en la consolidación de la arquitectura, el refinamiento del WAF, el control de acceso, la implementación de un entorno controlado de pruebas y la preparación de la entrega documental definitiva.

## 4. Tecnologías utilizadas

- Google Cloud Platform (GCP).
- Google Cloud Shell.
- Google Cloud Armor.
- Google Cloud Run.
- Google Compute Engine.
- Google Cloud Load Balancing.
- Google Artifact Registry.
- Google Cloud Logging.
- Identity-Aware Proxy (IAP).
- Identity and Access Management (IAM).
- OS Login.
- Virtual Private Cloud (VPC).
- Debian GNU/Linux.
- Docker.
- Node.js y Express.
- Bash.
- Python.
- Git y GitHub.
- OpenSSL.
- cURL.
- HTTPie.
- Pytest.
- ShellCheck.
- Bats.
- SHA256.
- OWASP Core Rule Set 3.3.

## 5. Arquitectura de infraestructura

La arquitectura implementada comprende los siguientes componentes:

- Balanceador de carga externo con conectividad HTTPS.
- Certificado TLS para el entorno del prototipo.
- URL Map para la distribución de solicitudes.
- Backend Services correspondientes a los entornos V1 y V2.
- Políticas de seguridad mediante Cloud Armor.
- Serverless Network Endpoint Groups.
- Aplicación desplegada en Cloud Run.
- Revisión de aplicación asociada a v2-test.
- Repositorio de imágenes en Artifact Registry.
- Registro y monitoreo mediante Cloud Logging.
- Máquina virtual QA Gateway para validaciones controladas.
- Acceso administrativo mediante IAP y OS Login.
- Reglas de firewall para el control de ingreso y egreso.

El documento de arquitectura R4-FINAL-QA contiene la descripción técnica actualizada de estos componentes y sus relaciones.

## 6. Aportes individuales realizados

### Infraestructura y conectividad

- Verificación de los componentes de infraestructura desplegados en GCP.
- Validación de conectividad HTTPS.
- Verificación del certificado TLS y sus parámetros de conexión.
- Validación de las relaciones entre el balanceador de carga, los servicios backend y Cloud Run.
- Verificación de las restricciones de ingreso de Cloud Run.
- Comprobación de la correspondencia entre el código de aplicación y los archivos contenidos en la imagen desplegada.

### Seguridad perimetral

- Configuración y validación de políticas de Cloud Armor.
- Implementación de controles de acceso mediante direcciones IP autorizadas.
- Validación del comportamiento de acceso autorizado y no autorizado.
- Implementación y posterior retiro de autorizaciones temporales utilizadas durante las pruebas.
- Implementación del refinamiento R05 desarrollado en coordinación con Mauricio Martínez.
- Verificación de las cuatro exclusiones incorporadas en la regla SQLi P1000.
- Conservación de las reglas de protección SQLi y XSS.
- Generación de respaldos de configuración antes de los cambios implementados.

### Implementación de QA Gateway

- Creación y configuración de una máquina virtual Debian.
- Implementación de una red dedicada para el entorno de validación.
- Configuración de una dirección IP pública estática.
- Configuración de acceso mediante IAP y OS Login.
- Implementación de reglas restrictivas de ingreso y egreso.
- Autorización de QA Gateway mediante Cloud Armor.
- Configuración del entorno para realizar pruebas HTTPS.
- Instalación controlada de herramientas de mantenimiento, diagnóstico y automatización.
- Validación de herramientas mediante pruebas técnicas.

### Validaciones técnicas

- Ejecución de pruebas de conectividad HTTPS.
- Validación de solicitudes legítimas.
- Validación de bloqueo de solicitudes SQLi.
- Validación de bloqueo de solicitudes XSS.
- Verificación de restricciones de acceso.
- Correlación de solicitudes y eventos mediante Cloud Logging.
- Consolidación de resultados en la matriz de validaciones de infraestructura.

### Documentación y entrega

- Actualización de la bitácora individual.
- Actualización de la tarjeta Kanban.
- Consolidación de la arquitectura técnica.
- Elaboración de la matriz y resumen de validaciones.
- Recuperación de registros técnicos desde Cloud Shell y QA Gateway.
- Incorporación de evidencias colaborativas.
- Verificación de integridad mediante SHA256.
- Preparación y publicación de los entregables individuales en GitHub.

## 7. Resultados técnicos

| Componente o validación | Resultado |
|---|---|
| Conectividad HTTPS | Satisfactoria |
| Certificado TLS | Validado para el entorno de pruebas |
| Cloud Run | Revisión y artefacto identificados |
| QA Gateway | Implementado y operativo durante las pruebas |
| Acceso mediante IAP | Satisfactorio |
| Control de ingreso y egreso | Implementado |
| Solicitud legítima de comentario | HTTP 201 |
| Bloqueo SQLi | HTTP 403 |
| Bloqueo XSS | HTTP 403 en pruebas documentadas |
| Acceso no autorizado | HTTP 403 en pruebas documentadas |
| Refinamiento R05 | Implementado |
| Exclusiones SQLi en P1000 | Cuatro |
| Validación formal QA | Cierre comunicado por el responsable |
| Caso borde asociado a 942440 | Limitación residual documentada |

## 8. Consolidación de evidencias

Durante el cierre documental consolidé un inventario privado de 526 archivos físicos, incluyendo registros técnicos, respaldos, evidencias históricas, capturas, manifiestos de integridad y documentación colaborativa.

| Verificación | Resultado |
|---|---|
| Correspondencia individual de evidencias de Mauricio | 9/9 PASS |
| Manifiesto consolidado de Mauricio | 21/21 PASS |
| Comparaciones de evidencias de Cloud Shell | 5/5 PASS |
| Integridad de registros recuperados de QA Gateway | 43/43 PASS |
| Manifiesto de comparación integral | 9/9 PASS |

Las evidencias privadas se conservan fuera del repositorio público.

## 9. Entregables individuales

- Bitácora individual R4-FINAL-QA.
- Tarjeta Kanban definitiva R4-FINAL-QA.
- Documento de arquitectura R4-FINAL-QA.
- Diagrama de arquitectura de infraestructura.
- Matriz de validaciones R4-FINAL-QA.
- Resumen de validaciones R4-FINAL-QA.
- Evidencias seleccionadas para publicación.
- Scripts de infraestructura publicados durante las revisiones anteriores.
- README de cierre individual.

Las versiones anteriores se conservan como antecedentes del desarrollo del proyecto.

## 10. Participación colaborativa

La implementación del prototipo fue realizada mediante la coordinación de los integrantes del equipo SN-2.

- David Guzmán: implementación de infraestructura, conectividad, control de acceso, QA Gateway, aplicación de ajustes acordados y documentación técnica individual.
- Mauricio Martínez: análisis de seguridad, desarrollo de scripts de refinamiento y validaciones asociadas a R05.
- Edwin Gómez: ejecución y consolidación de las validaciones formales QA.
- Jhony: desarrollo de la aplicación y validaciones funcionales correspondientes.

Las actividades colaborativas se documentan respetando la autoría y responsabilidad de cada integrante.

## 11. Limitaciones técnicas

- El certificado TLS utilizado corresponde al entorno del prototipo y es autofirmado.
- El refinamiento R05 no representa la eliminación de todos los posibles falsos positivos.
- El caso borde asociado a la firma 942440 permanece documentado como limitación residual.
- Las exclusiones SQLi implementadas tienen el alcance de la regla P1000.
- El cierre formal QA fue comunicado por su responsable; no todas las pruebas reportadas fueron corroboradas independientemente mediante evidencias contemporáneas en mi entrega.
- Las pruebas realizadas no constituyen una certificación integral de seguridad.
- La verificación documental no comprende una auditoría exhaustiva de todos los manifiestos históricos ni una depuración completa de archivos duplicados.
- El estado documentado corresponde al corte de información de la entrega y no a una consulta en tiempo real de los recursos de GCP.

## 12. Repositorio

Repositorio oficial del proyecto:

https://github.com/Esme8906/Prototipo-de-seguridad-perimetral-WAF-SN2-ESIT-2026

Ubicación de los aportes individuales:

Fase 4 – Cierre y entrega / David_Guzman

## 13. Conclusión

Durante el desarrollo del proyecto fortalecí mis conocimientos y habilidades en infraestructura cloud, seguridad perimetral, administración de sistemas Linux, conectividad de redes, automatización de pruebas y documentación técnica.

La implementación de QA Gateway permitió disponer de un entorno controlado para las validaciones del prototipo, mientras que los ajustes realizados en Cloud Armor contribuyeron al refinamiento de los mecanismos de seguridad.

Con la consolidación y publicación de los entregables definitivos, doy por concluida mi participación correspondiente a las actividades ejecutadas durante la Fase 4.

**Estado final: ENTREGA INDIVIDUAL COMPLETADA.**

David Guzmán  
Ingeniero de Infraestructura Jr.  
Equipo SN-2  
ESIT – 2026
