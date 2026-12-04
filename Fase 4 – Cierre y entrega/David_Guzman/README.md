# WAF Shield Cloud - SN2 - Fase 4

## Identificacion

- Integrante: David Guzman
- Rol: Ingeniero de Infraestructura Jr.
- Equipo: SN-2
- Fase: Cierre y entrega final
- Fecha de actualizacion: 04/12/2026
- Estado: Consolidacion individual R3 - QA formal pendiente

## 1. Objetivo

Consolidar, verificar y documentar la infraestructura
del prototipo de seguridad perimetral WAF Shield Cloud,
garantizando la trazabilidad de las configuraciones,
los respaldos y las evidencias tecnicas.

## 2. Contribuciones individuales

- Verificacion de la arquitectura en Google Cloud.
- Validacion de HTTPS y certificados TLS.
- Revision de la conectividad y restricciones de ingreso.
- Verificacion del balanceador y backend V2.
- Complementacion de los scripts de Mauricio Martinez.
- Incorporacion de controles de respaldo e integridad.
- Incorporacion de controles previos y posteriores.
- Validacion y correlacion de registros de Cloud Logging.
- Administracion de accesos temporales para pruebas.
- Verificacion de la restauracion de la politica WAF.
- Consolidacion de evidencias y respaldos.
- Verificacion SHA256 de los archivos de entrega.

## 3. Scripts complementados

Los scripts revisados derivan de los aportes originales
de Mauricio Martinez. Se conserva la autoria original
y se documentan las complementaciones de infraestructura.

### 01_refinamiento_waf_v2_rev_dg.sh

Incluye controles de autorizacion, respaldos,
verificacion del estado previo y posterior,
y registro de fallos parciales.

### 02_validacion_qa_r05_rev_dg.sh

Incluye validacion TLS, captura de resultados HTTP,
correlacion con Cloud Logging y clasificacion
de resultados de QA.

Estas versiones corresponden al estado anterior
al nuevo refinamiento R-05 del 4 de diciembre.

No ejecutar automaticamente los scripts.

## 4. Resultados verificados

- Despliegue de P900 y P2000 en WAF V2.
- Conservacion de P1000 y P1100.
- Validacion historica de HTTPS.
- 26 pruebas simuladas de componentes exitosas.
- 26 pruebas simuladas de regresion exitosas.
- 29 registros de pruebas funcionales de Jhony.
- 26 decisiones ACCEPT.
- 3 decisiones DENY.
- Retiro de la autorizacion temporal P2100.
- Restauracion verificada de la configuracion V2.
- Default DENY confirmado mediante HTTP 403.
- Integridad SHA256 de los respaldos verificada.

Las pruebas simuladas no equivalen a la ejecucion
formal de la matriz QA de Edwin Gomez.

### Validaciones individuales del 4 de diciembre

- GET /healthcheck: HTTP 200, P2100, ACCEPT.
- POST /comments legitimo: HTTP 201, P2100, ACCEPT.
- Retiro de la autorizacion temporal individual P2100.
- GET /healthcheck posterior al retiro: HTTP 403.
- Default DENY confirmado por prioridad 2147483647.
- Comparacion de las cinco reglas originales: PASS.
- Integridad de evidencias de acceso: 12 de 12.
- Correlacion de resultados mediante Cloud Logging.

Estas pruebas constituyen validaciones individuales
de infraestructura y no sustituyen el QA formal.

## 5. Estado de infraestructura

Fecha de consulta: 04/12/2026.

Politica: waf-shield-policy-v2

Fingerprint: Ox4DooRg9cY=

| Prioridad | Funcion | Accion |
| --- | --- | --- |
| 900 | Proteccion XSS | DENY 403 |
| 1000 | Proteccion SQLi | DENY 403 |
| 1100 | Proteccion XSS | DENY 403 |
| 2000 | Acceso temporal QA | ALLOW |
| 2147483647 | Bloqueo por defecto | DENY 403 |

La regla temporal P2100 permanece ausente.

### Verificacion de Cloud Run

- Revision V2: waf-shield-app-00002-vxt.
- Estado de revision: Ready.
- Restriccion de ingreso mediante balanceador.
- Imagen verificada mediante digest SHA256.
- Siete archivos funcionales identicos al codigo fuente.
- Seis pruebas unitarias de aplicacion exitosas.
- No fue necesario redesplegar la aplicacion.

La aplicacion corresponde al aporte de Jhony.
Mi contribucion fue verificar su despliegue,
integridad y funcionamiento en infraestructura.

## 6. Organizacion de archivos

- scripts/: complementaciones de infraestructura.
- configuraciones/: resumen del estado WAF.
- evidencias/: resultados tecnicos derivados.
- validaciones/: resultados y matrices de validacion.
- documentacion/: bitacora y documentos tecnicos.

Los registros completos y respaldos internos
se conservan separadamente en Cloud Shell.

## 7. Verificacion de integridad

Desde el directorio principal de los aportes:

    sha256sum -c SHA256SUMS-evidencias

Para verificar los scripts:

    cd scripts
    sha256sum -c SHA256SUMS

## 8. Actividades pendientes

- Confirmar el alcance del refinamiento R-05.
- Determinar con QA si R05 requiere refinamiento adicional.
- Actualizar la expectativa HTTP 201 de QA02.
- Completar la reprueba formal de Edwin Gomez.
- Confirmar el cierre de R-05.
- Retirar las autorizaciones temporales restantes.
- Revisar los permisos IAM temporales.
- Completar verificaciones finales de V1 e IAM.
- Validar la vigencia final del contenido de la bitacora R3 y su correspondencia con las evidencias tecnicas.
- Publicar los aportes definitivos en GitHub.

## 9. Limitaciones

Los resultados funcionales historicos no constituyen
el cierre formal de R-05.

La distribucion ACCEPT y DENY no representa
un porcentaje de aprobacion de QA.

El nuevo script 03 de Mauricio Martinez permanece
pendiente de implementacion coordinada.

Los dos bloqueos historicos de P1000 requieren
confirmacion de la naturaleza de las solicitudes.

La configuracion V1 y los permisos IAM requieren
una nueva verificacion de cierre.

## 10. Referencia del repositorio

Version del repositorio: 04/12/2026.

Commit de referencia:

75f226db948aaa458217b98b99e0ef988f371fc7

