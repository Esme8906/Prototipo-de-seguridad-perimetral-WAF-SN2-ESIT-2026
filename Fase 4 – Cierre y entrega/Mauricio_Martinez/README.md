# 🛡️ Fase 4 — Cierre Técnico, Subsanación WAF y Gobernanza FinOps

[![Proyecto](https://img.shields.io/badge/Proyecto-WAF%20Shield%20Cloud%20SN--2-0A66C2?style=flat-square&logo=googlecloud)](https://github.com/Esme8906/Prototipo-de-seguridad-perimetral-WAF-SN2-ESIT-2026)
[![Fase](https://img.shields.io/badge/Fase-4%20(Cierre%20y%20Entrega)-10B981?style=flat-square)](#)
[![Auditoría](https://img.shields.io/badge/Observaciones%20F3-100%25%20Subsanadas-059669?style=flat-square)](#)
[![FinOps](https://img.shields.io/badge/Costo%20Auditado-%240.00%20USD-2563EB?style=flat-square)](#)

| Atributo del Entregable | Detalle Técnico |
| :--- | :--- |
| **Institución / Programa** | Escuela Superior de Innovación y Tecnología (ESIT) — Estancia Profesional 2026 (Ciclo 06) |
| **Proyecto Principal** | `Prototipo-de-seguridad-perimetral-WAF-SN2-ESIT-2026` |
| **Responsable Técnico** | **Mauricio Martínez** (`@Mauricio-coder783`) — *Ingeniero de Ciberseguridad (Equipo SN-2)* |
| **Colaboración QA (SN-2)** | **David Guzman** *(Endurecimiento QA e integridad `SHA256`)* • **Edwin Gomez** *(Validación QA Gateway)* |
| **Tutor Académico** | Carlos G. Rodriguez |
| **Fecha de Cierre** | 5 de diciembre de 2026 (UTC) |
| **Entorno Oficial Auditado** | `proyecto-7-waf-shield-cloud` • Política activa: `waf-shield-policy-v2` |
| **Entorno Sandbox Efímero** | `waf-shield-esit-sn2-2026` • Política: `waf-sandbox-policy-f4` *(Destruido / `Listed 0 items`)* |

---

## 1. Propósito y Alcance de la Entrega

Este directorio consolida los artefactos técnicos, scripts reproducibles, telemetría nativa extraída de **Google Cloud Logging** (`jsonPayload.enforcedSecurityPolicy`) y comprobantes oficiales de **Google Cloud Billing** correspondientes a la **Fase 4**. 

El cierre documenta de forma verificable:
1. La **subsanación quirúrgica** del falso positivo `R-05` sobre el endpoint productivo `POST /comments`.
2. La **validación empírica de precedencia de reglas** y ventanas de control de tasa (`throttle`) en un laboratorio serverless aislado.
3. La **mitigación automática en el borde** frente a tráfico real de botnets externas (`Mozi.m`).
4. El **cierre FinOps auditado** con destrucción total de recursos (`Listed 0 items`) y desvinculación de facturación (`billingEnabled: false`).

---

## 2. Resumen Ejecutivo de Resultados Auditados

| Dimensión / Hallazgo | Entorno Evaluado | Intervención Técnica | Evidencia Nativa Verificada |
| :--- | :--- | :--- | :--- |
| **Falso Positivo `R-05` (`POST /comments`)** | `proyecto-7-waf-shield-cloud` (`waf-shield-policy-v2`) | Exclusión granular (`opt_out_rule_ids`) de 4 firmas OWASP CRS 3.3 (`942260`, `942340`, `942431`, `942432`) en regla `P1000` mediante `03_refinamiento_r05.sh`. | Flujo legítimo permitido (`HTTP/2 201` en `P2050`); inyección SQL (`' OR '1'='1` $\rightarrow$ `942180`) y caso borde (`O'Connor + --` $\rightarrow$ `942440`) bloqueados (`HTTP/2 403`). |
| **Precedencia de Reglas y Rate Limiting** | `waf-shield-esit-sn2-2026` (`waf-sandbox-policy-f4`) | Permutación controlada de prioridades: **Escenario A** (`P1000` Throttle $\rightarrow$ `P2000` SQLi) y **Escenario B** (`P1000` SQLi $\rightarrow$ `P1100` XSS $\rightarrow$ `P2000` Throttle). | `P1000` Throttle corta exceso de tasa con `HTTP 429` antes de evaluar L7; `P1000` OWASP CRS detiene cargas SQLi/XSS con `HTTP 403` (`942180` / `942431`). |
| **Defensa Real en Borde frente a Botnets** | `waf-shield-esit-sn2-2026` (`34.149.23.250`) | Inspección activa en borde durante la ventana pública del sandbox (`2026-12-05T23:31:17Z`). | Intento de RCE de botnet IoT (`Mozi.m` en `/setup.cgi`) bloqueado en borde (`HTTP 403`, firma `942431`); escaneos de rutas inexistentes (`/.git/HEAD`, `ScreenConnect`) rechazados con `HTTP 404`. |
| **Gobernanza FinOps y Cierre de Recursos** | `waf-shield-esit-sn2-2026` y `logimap-504800` | Destrucción ordenada de infraestructura, verificación oficial de inventario vacío e inhabilitación de facturación (`billingEnabled: false`). | Inventario en `Listed 0 items` (`2026-12-05T23:37:41Z`); tabla de costos oficial en `$0.00` (Factura `5765002710`). |

---

## 3. Arquitectura Validada en Google Cloud Platform

Para garantizar paridad arquitectónica con el despliegue productivo sin incurrir en costos de máquinas virtuales, el laboratorio de validación operó bajo una topología *serverless* gestionada:

```text
[Cliente / Tráfico HTTP-HTTPS Externo]
       │
       ▼
[Global External HTTP(S) Load Balancer]  (Sandbox: 34.149.23.250 | Oficial: 34.160.56.213)
       │
       ├──► [Política Cloud Armor WAF] (Evaluación Secuencial por Prioridad Ascendente)
       │        ├── Reglas OWASP CRS 3.3 (SQLi / XSS)  ──► HTTP 403 (DENY)
       │        └── Control de Tasa (Throttle 5 req/60s) ──► HTTP 429 (DENY)
       │
       ▼
[Serverless Network Endpoint Group (neg-sandbox-waf)]
       │
       ▼
[Cloud Run Service (waf-sandbox-webapp, contenedor minimalista puerto 8080)]
```

---

## 4. Estructura del Directorio

```text
Mauricio_Martinez/
├── README.md                                                    # Guía ejecutiva y técnica de la entrega (este archivo)
├── Informe_Tecnico_y_Bitacora_Fase4_Mauricio_Martinez.docx      # Informe técnico final consolidado, comparativas y anexo visual
├── Bitacora_Oficial_Fase4_Mauricio_Martinez.docx                # Formato oficial ESIT de bitácora semanal diligenciado
├── webapp.zip                                                   # Paquete base de la aplicación web evaluada
├── scripts/
│   ├── 01_refinamiento_waf_v2.sh                                # Iteración 1: propuesta inicial de ajuste en waf-shield-policy-v2
│   ├── 02_validacion_qa_r05.sh                                  # Iteración 1: batería inicial de pruebas QA
│   ├── 03_refinamiento_r05.sh                                   # Iteración 3 (Definitiva): opt_out_rule_ids selectivos en P1000
│   └── panel_evidencias_f4.py                                   # Consola web local para auditoría cruzada de JSON nativos
├── entrega-qa/
│   ├── originales/                                              # Scripts base previos a la revisión QA
│   ├── revisados/                                               # Iteración 2: scripts endurecidos (_rev_dg.sh) por David Guzman
│   ├── evidencias/                                              # Matrices de simulación, trazas y verificación SHA256SUMS
│   └── README-QA.txt                                            # Documentación del paquete de transferencia QA
└── evidencias/
    ├── logs_oficial_completo.json                               # Telemetría nativa Cloud Logging (entorno oficial V2)
    ├── logs_sandbox_completo.json                               # Telemetría nativa Cloud Logging (entorno sandbox)
    ├── logs_nativos_sandbox.yaml                                # Evidencia nativa HTTP 429 (Escenario A — Precedencia Throttle)
    ├── logs_nativos_403_escenarioB.yaml                         # Evidencia nativa HTTP 403 (Escenario B — Bloqueo L7)
    ├── comprobante_eliminacion_inventario.txt                   # Auditoría oficial con Listed 0 items (2026-12-05T23:37:41Z)
    ├── 127.0.0.1_8050-Panel-QA-&-Subsanaci.jpg                  # Captura unificada del tablero de validación cruzada
    └── *.png                                                    # Capturas de consola CLI, Cloud Logging y Google Cloud Billing ($0.00)
```

---

## 5. Trazabilidad de Evolución de Scripts (`01` $\rightarrow$ `rev_dg` $\rightarrow$ `03`)

Para asegurar control de cambios sin pérdida de contexto técnico, se conservan las tres etapas evolutivas de automatización:

1. **Iteración 1 (`scripts/01_refinamiento_waf_v2.sh` y `scripts/02_validacion_qa_r05.sh`):** Primera aproximación que excluía la ruta completa (`request.path != '/comments'`) en `P1000`. Se descartó como versión final porque dejaba `/comments` sin inspección SQLi.
2. **Iteración 2 (`entrega-qa/revisados/*_rev_dg.sh`):** Revisión de endurecimiento QA elaborada por David Guzman incorporando respaldo previo automático, verificación criptográfica (`SHA256SUMS`) y simulaciones locales.
3. **Iteración 3 — Configuración Activa (`scripts/03_refinamiento_r05.sh`):** Script definitivo aplicado sobre `waf-shield-policy-v2` (`P1000`), sustituyendo la exclusión amplia de ruta por exclusiones granulares (`opt_out_rule_ids`) de 4 firmas específicas:

```cel
evaluatePreconfiguredWaf('sqli-v33-stable', {
  'opt_out_rule_ids': [
    'owasp-crs-v030301-id942260-sqli',
    'owasp-crs-v030301-id942340-sqli',
    'owasp-crs-v030301-id942431-sqli',
    'owasp-crs-v030301-id942432-sqli'
  ]
})
```

---

## 6. Reproducción del Tablero Local de Auditoría (`panel_evidencias_f4.py`)

El script `scripts/panel_evidencias_f4.py` permite auditar localmente los archivos JSON nativos exportados desde Google Cloud Logging (`evidencias/logs_sandbox_completo.json` y `evidencias/logs_oficial_completo.json`) utilizando únicamente la librería estándar de Python 3:

```bash
cd "Fase 4 – Cierre y entrega/Mauricio_Martinez/scripts"
python3 panel_evidencias_f4.py
# Abrir en el navegador: http://127.0.0.1:8050
```

---

## 7. Certificación de Cierre FinOps

En cumplimiento estricto de las observaciones de auditoría de Fase 3, no se utilizan estimaciones manuales de costos:
* **Inventario final auditado:** Verificado el `2026-12-05T23:37:41Z` en `evidencias/comprobante_eliminacion_inventario.txt` con **`Listed 0 items`** en Servicios Cloud Run, Políticas Cloud Armor, Forwarding Rules e IPs Estáticas.
* **Respaldo oficial de facturación:** Tabla oficial de costos de Google Cloud Billing (Factura `5765002710`, cierre noviembre 2026: **`$0.00`**) e informe del período diciembre 2026 (**`$0.00`**), con cuentas de facturación desvinculadas (`billingEnabled: false`) en `waf-shield-esit-sn2-2026` y `logimap-504800`.