============================================================
WAF SHIELD CLOUD - ESIT - SN-2 - FASE 4
TRANSFERENCIA TECNICA QA R-05 / V-05 / XSS P900
============================================================

RESPONSABILIDADES

Autor original: Mauricio
Complemento infraestructura: David Guzman
Validacion QA: Edwin

ENTORNO

Proyecto: proyecto-7-waf-shield-cloud
Politica: waf-shield-policy-v2
Host: v2-test.waf-shield.test
IP balanceador: 34.160.56.213

ESTADO DE ENTREGA

Siete de ocho casos HTTP integrados.
Implementacion GCP pendiente de autorizacion.
Validacion funcional pendiente.
QA-07 pendiente de definicion.

VALIDACIONES COMPLETADAS

- Infraestructura y enrutamiento V2.
- Certificado SSL/TLS vigente.
- TLS 1.3 y hostname verificado.
- Respaldos de configuracion.
- Consulta Cloud Logging.
- Escenarios simulados: 26/26.
- Regresion de portabilidad: 26/26.
- Integridad evidencias portabilidad: 95/95.
- Controles de entrada APPLY: 2/2.
- Controles de entrada QA: 4/4.
- Prevalidaciones finales: 2/2.
- Integridad evidencias finales: 10/10.
- Integridad originales: 3/3.
- Sintaxis scripts revisados: 2/2.

CONFIGURACION ACTUAL

P1000: SQLi DENY 403.
P1100: XSS DENY 403.
Default: DENY 403.

CONFIGURACION PROPUESTA

P900: XSS DENY 403.
P1000: SQLi sin nuevas excepciones.
P1100: conservar temporalmente.
P2000: ALLOW temporal para IP QA confirmada.
Default: DENY 403.

Excepcion general SQLi /comments: NO APLICADA.

CONTENIDO

originales/      Scripts originales de Mauricio.
revisados/       Scripts complementados.
certificados/    Certificado publico SSL.
pruebas-locales/ Escenarios simulados.
evidencias/      Registros de validaciones.

MODOS DE OPERACION

Script 01:
--check       Prevalidacion sin cambios GCP.
--apply       Implementacion condicionada.

Script 02:
--check       Prevalidacion sin bateria HTTP.
--run         Ejecuta QA-01 a QA-06.
--deny-check  Ejecuta QA-08 desde otro origen.

APPLY, RUN y DENY-CHECK requieren IP QA confirmada
y el argumento --authorized.

--authorized es una declaracion del operador.
No sustituye la aprobacion del equipo.

REQUISITOS PENDIENTES

- Aprobacion del equipo.
- IP publica confirmada de Edwin.
- Permisos GCP correspondientes.
- Confirmacion de endpoints y respuestas esperadas.
- Autorizacion de solicitudes POST.
- Solicitud especifica del falso positivo R-05.
- Origen independiente para QA-08.

BATERIA QA

QA-01: GET legitimo /healthcheck.
QA-02: POST legitimo /comments.
QA-03: XSS GET /search.
QA-04: XSS POST /comments.
QA-05: SQLi GET /search.
QA-06: GET legitimo /search.
QA-07: SQLi POST /comments, pendiente de definicion.
QA-08: Rechazo de IP no autorizada.

TRAZABILIDAD

Se conservan los cinco casos originales de Mauricio.
El caso QA-02 hace referencia al cierre V-05.
La correspondencia R-05/V-05 requiere confirmacion.
QA-02 no demuestra por si sola el cierre R-05.

ACTIVIDADES POSTERIORES

- Implementar configuracion autorizada.
- Ejecutar pruebas funcionales.
- Correlacionar resultados con Cloud Logging.
- Evaluar falso positivo R-05.
- Revisar necesidad de conservar P1100.
- Retirar P2000 previa autorizacion.
- Verificar Default DENY.
- Revisar permisos IAM temporales.
- Actualizar bitacora Fase 4.

LIMITACIONES

Las simulaciones no son pruebas funcionales.
La integracion final tiene sintaxis validada,
pero no ha sido ejecutada funcionalmente.

Pruebas funcionales: 0/8.

No modificar V1.
No distribuir claves privadas SSL.
No ejecutar cambios sin autorizacion del equipo.

============================================================
