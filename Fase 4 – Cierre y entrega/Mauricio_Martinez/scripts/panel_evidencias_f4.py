import json
import webbrowser
from http.server import HTTPServer, BaseHTTPRequestHandler
from datetime import datetime

HTML_TEMPLATE = f"""<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<title>Panel QA & Subsanación WAF - Fase 4 (@Mauricio-coder783)</title>
<style>
  * {{ box-sizing: border-box; }}
  body {{ font-family: 'Segoe UI', system-ui, sans-serif; background: #0f172a; color: #e2e8f0; margin: 0; padding: 20px; }}
  .container {{ max-width: 1240px; margin: auto; }}
  .header {{ background: #1e293b; border-left: 5px solid #38bdf8; padding: 16px 22px; border-radius: 8px; margin-bottom: 18px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 14px; }}
  h1 {{ margin: 0 0 4px 0; font-size: 19px; color: #f8fafc; }}
  .sub {{ color: #94a3b8; font-size: 12.5px; }}
  .controls {{ display: flex; flex-wrap: wrap; gap: 10px; align-items: center; }}
  .file-box {{ background: #0f172a; border: 1px dashed #38bdf8; padding: 8px 12px; border-radius: 6px; font-size: 12px; }}
  .file-box label {{ font-weight: 600; color: #7dd3fc; display: block; margin-bottom: 4px; }}
  input[type="file"] {{ color: #cbd5e1; font-size: 11px; max-width: 210px; }}
  .grid {{ display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 18px; }}
  .card {{ background: #1e293b; padding: 14px; border-radius: 8px; border: 1px solid #334155; }}
  .card h3 {{ margin: 0; font-size: 11px; color: #94a3b8; text-transform: uppercase; }}
  .card .val {{ font-size: 20px; font-weight: 700; margin-top: 5px; color: #38bdf8; }}
  .section {{ background: #1e293b; padding: 18px; border-radius: 8px; border: 1px solid #334155; margin-bottom: 18px; overflow-x: auto; }}
  h2 {{ margin: 0 0 12px 0; font-size: 15px; color: #f8fafc; border-bottom: 1px solid #334155; padding-bottom: 8px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 8px; }}
  table {{ width: 100%; border-collapse: collapse; font-size: 12.5px; table-layout: fixed; }}
  th, td {{ text-align: left; padding: 8px 10px; border-bottom: 1px solid #334155; word-wrap: break-word; overflow-wrap: break-word; word-break: break-word; vertical-align: top; }}
  th {{ background: #0f172a; color: #94a3b8; font-weight: 600; }}
  .col-ts {{ width: 15%; }}
  .col-url {{ width: 34%; }}
  .col-st {{ width: 10%; }}
  .col-pr {{ width: 9%; }}
  .col-ac {{ width: 14%; }}
  .col-sg {{ width: 18%; }}
  .badge {{ display: inline-block; padding: 2px 7px; border-radius: 4px; font-weight: 600; font-size: 11.5px; }}
  .ok {{ background: #065f46; color: #6ee7b7; }}
  .warn {{ background: #78350f; color: #fcd34d; }}
  .deny {{ background: #7f1d1d; color: #fca5a5; }}
  code {{ background: #0f172a; padding: 2px 5px; border-radius: 4px; color: #7dd3fc; font-size: 11.5px; }}
  .filter-chk {{ font-size: 12px; color: #cbd5e1; font-weight: normal; cursor: pointer; }}
</style>
</head>
<body>
<div class="container">
  <div class="header">
    <div>
      <h1>Consolidado Técnico de Validación WAF — Fase 4 (Cierre y Subsanación)</h1>
      <div class="sub">Responsable: Mauricio Martínez (@Mauricio-coder783) | Generado: {datetime.utcnow().strftime('%Y-%m-%d %H:%M:%S')} UTC | Telemetría Nativa Cloud Logging</div>
    </div>
    <div class="controls">
      <div class="file-box">
        <label for="jsonSandbox">1. JSON Sandbox (waf-shield-esit-sn2-2026):</label>
        <input type="file" id="jsonSandbox" accept=".json">
      </div>
      <div class="file-box">
        <label for="jsonOficial">2. JSON Oficial (proyecto-7-waf-shield-cloud):</label>
        <input type="file" id="jsonOficial" accept=".json">
      </div>
    </div>
  </div>

  <div class="grid">
    <div class="card"><h3>Precedencia Escenario A</h3><div class="val">P1000 Throttle → 429</div></div>
    <div class="card"><h3>Precedencia Escenario B</h3><div class="val">P1000/1100 WAF → 403</div></div>
    <div class="card"><h3>R-05 POST /comments</h3><div class="val">HTTP 201 (4 Opt-outs)</div></div>
    <div class="card"><h3>Regresión SQLi / Borde</h3><div class="val">HTTP 403 (942180/440)</div></div>
  </div>

  <div class="section">
    <h2>
      <span>1. Telemetría Nativa Sandbox (waf-shield-esit-sn2-2026) — Precedencia Throttle vs. Firmas</span>
      <label class="filter-chk"><input type="checkbox" id="chkSoloPruebas" checked> Ocultar escaneos de bots externos (.git, setup.cgi, etc.)</label>
    </h2>
    <table>
      <thead>
        <tr>
          <th class="col-ts">Timestamp UTC</th>
          <th class="col-url">Request URL</th>
          <th class="col-st">Estado</th>
          <th class="col-pr">Regla</th>
          <th class="col-ac">Acción / Outcome</th>
          <th class="col-sg">Firma / Detalle Nativo</th>
        </tr>
      </thead>
      <tbody id="tbodySandbox">
        <tr><td colspan="6">Carga <code>logs_sandbox_completo.json</code> arriba para visualizar las pruebas.</td></tr>
      </tbody>
    </table>
  </div>

  <div class="section">
    <h2>
      <span>2. Telemetría Nativa Entorno Oficial (proyecto-7-waf-shield-cloud) — Cierre Hallazgo R-05</span>
      <span id="ofStatus" style="font-size:12px; color:#94a3b8;">Carga logs_oficial_completo.json arriba</span>
    </h2>
    <table>
      <thead>
        <tr>
          <th class="col-ts">Timestamp UTC</th>
          <th class="col-url">Endpoint / IP Origen</th>
          <th class="col-st">Estado</th>
          <th class="col-pr">Regla</th>
          <th class="col-ac">Acción</th>
          <th class="col-sg">Firma CRS / Resultado</th>
        </tr>
      </thead>
      <tbody id="tbodyOficial">
        <tr><td colspan="6">Carga <code>logs_oficial_completo.json</code> arriba para visualizar el cierre de R-05.</td></tr>
      </tbody>
    </table>
  </div>
</div>

<script>
let sandboxData = [];

function renderSandbox() {{
  const tbody = document.getElementById('tbodySandbox');
  const soloPruebas = document.getElementById('chkSoloPruebas').checked;
  tbody.innerHTML = '';
  sandboxData.forEach(item => {{
    if (item.error) return;
    const req = item.httpRequest || {{}};
    const url = req.requestUrl || '-';
    if (soloPruebas) {{
      const esPrueba = url.endsWith(':250/') || url.includes('?id=') || url.includes('?q=');
      if (!esPrueba) return;
    }}
    const ts = (item.timestamp || '').slice(0, 19).replace('T', ' ');
    const status = String(req.status || '-');
    const sec = (item.jsonPayload && item.jsonPayload.enforcedSecurityPolicy) || {{}};
    const prio = sec.priority !== undefined ? 'P' + sec.priority : '-';
    const action = sec.configuredAction || '-';
    const outcome = sec.outcome || '-';
    const rlOut = (sec.rateLimitAction && sec.rateLimitAction.outcome) || '';
    const exprs = (sec.preconfiguredExprIds && sec.preconfiguredExprIds.length)
      ? sec.preconfiguredExprIds.join(', ')
      : (rlOut || '-');
    const badge = status.startsWith('2') ? 'ok' : (status === '429' ? 'warn' : 'deny');

    tbody.innerHTML += `
      <tr>
        <td><code>${{ts}}Z</code></td>
        <td><code>${{url}}</code></td>
        <td><span class="badge ${{badge}}">HTTP ${{status}}</span></td>
        <td><strong>${{prio}}</strong></td>
        <td>${{action}} / ${{outcome}}</td>
        <td><code>${{exprs}}</code></td>
      </tr>`;
  }});
}}

document.getElementById('chkSoloPruebas').addEventListener('change', renderSandbox);

document.getElementById('jsonSandbox').addEventListener('change', function(e) {{
  const file = e.target.files[0];
  if (!file) return;
  const reader = new FileReader();
  reader.onload = evt => {{
    sandboxData = JSON.parse(evt.target.result);
    renderSandbox();
  }};
  reader.readAsText(file);
}});

document.getElementById('jsonOficial').addEventListener('change', function(e) {{
  const file = e.target.files[0];
  if (!file) return;
  const reader = new FileReader();
  reader.onload = evt => {{
    const data = JSON.parse(evt.target.result);
    const tbody = document.getElementById('tbodyOficial');
    tbody.innerHTML = '';
    data.forEach(item => {{
      if (item.error) return;
      const ts = (item.timestamp || '').slice(0, 19).replace('T', ' ');
      const req = item.httpRequest || {{}};
      const url = (req.requestUrl || '-') + ' (' + (req.remoteIp || '-') + ')';
      const status = String(req.status || '-');
      const sec = (item.jsonPayload && item.jsonPayload.enforcedSecurityPolicy) || {{}};
      const prio = sec.priority !== undefined ? 'P' + sec.priority : '-';
      const action = sec.configuredAction || '-';
      const exprs = (sec.preconfiguredExprIds && sec.preconfiguredExprIds.length)
        ? sec.preconfiguredExprIds.join(', ')
        : 'Permitido (4 Opt-outs aplicados)';
      const badge = status.startsWith('2') ? 'ok' : 'deny';

      tbody.innerHTML += `
        <tr>
          <td><code>${{ts}}Z</code></td>
          <td><code>${{url}}</code></td>
          <td><span class="badge ${{badge}}">HTTP ${{status}}</span></td>
          <td><strong>${{prio}}</strong></td>
          <td>${{action}}</td>
          <td><code>${{exprs}}</code></td>
        </tr>`;
    }});
    document.getElementById('ofStatus').textContent = `✔ Cargado desde ${{file.name}}`;
    document.getElementById('ofStatus').style.color = '#6ee7b7';
  }};
  reader.readAsText(file);
}});
</script>
</body>
</html>"""

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-type", "text/html; charset=utf-8")
        self.end_headers()
        self.wfile.write(HTML_TEMPLATE.encode("utf-8"))

if __name__ == "__main__":
    port = 8050
    print(f"Abriendo tablero unificado en http://127.0.0.1:{port} ...")
    webbrowser.open(f"http://127.0.0.1:{port}")
    HTTPServer(("127.0.0.1", port), Handler).serve_forever()