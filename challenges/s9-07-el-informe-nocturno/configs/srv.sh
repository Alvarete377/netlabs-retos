python3 - <<'PY'
import json, os, random, shutil
r = random.Random()
shutil.rmtree("/var/log/flota", ignore_errors=True)
shutil.rmtree("/var/lib/informe", ignore_errors=True)
os.makedirs("/var/log/flota")
pool = ["web 01", "web 02", "bd-01", "cache-01", "correo", "proxy 1", "dns-02", "copias", "vpn-01"]
nombres = r.sample([n for n in pool if " " in n], 1) + r.sample([n for n in pool if " " not in n], 3)
nombres += r.sample([n for n in pool if n not in nombres], 3)
malo = r.choice(nombres) if os.environ.get("MALO", "1") == "1" else None
archivos, ok, fallidos = {}, [], []
for n in nombres:
    lineas = []
    cuenta = {}
    for i in range(r.randint(20, 80)):
        nivel = r.choice(["INFO", "INFO", "INFO", "WARN", "ERROR", "DEBUG"])
        cuenta[nivel] = cuenta.get(nivel, 0) + 1
        lineas.append(f"2026-12-0{r.randint(1, 7)}T{r.randint(0, 23):02d}:{r.randint(0, 59):02d}:00 {nivel} evento {i} en {n}\n")
    data = "".join(lineas).encode()
    if n == malo:
        data += b"2026-12-07T23:59:00 ERROR \xff\xfe\xfd basura del disco\n"
        fallidos.append(n)
    else:
        ok.append(n)
        archivos[n] = {"archivo": n + ".log", "lineas": len(lineas), "niveles": cuenta}
    open(f"/var/log/flota/{n}.log", "wb").write(data)
json.dump({"archivos": archivos, "ok": sorted(ok), "fallidos": sorted(fallidos)}, open("/tmp/flota-esperado", "w"))
PY
rm -f /tmp/flota-esperado
cat > /usr/local/bin/analiza-flota <<'EOF'
#!/usr/bin/env python3
"""analiza-flota LOG: cuenta las líneas de un log de la flota por nivel y deja el resultado en JSON."""
import json
import os
import sys
import time
from collections import Counter

SALIDA = "/tmp/analisis.json"


def analizar(ruta):
    niveles = Counter()
    lineas = 0
    with open(ruta, encoding="utf-8") as f:
        for linea in f:
            partes = linea.split()
            if len(partes) >= 2:
                niveles[partes[1]] += 1
            lineas += 1
    return {"archivo": os.path.basename(ruta), "lineas": lineas, "niveles": dict(niveles)}


def main():
    try:
        datos = analizar(sys.argv[1])
    except Exception:
        datos = {}
    with open(SALIDA, "w", encoding="utf-8") as f:
        json.dump(datos, f)
    time.sleep(1)  # avisa al inventario de que el servidor ya está analizado (tarda ~1 s)


main()
EOF
chmod 755 /usr/local/bin/analiza-flota
cat > /usr/local/bin/informe-nocturno <<'EOF'
#!/bin/bash
# informe-nocturno: analiza los logs de la flota (3 a la vez) y deja un JSON por servidor y un resumen.
set -u
ORIGEN=/var/log/flota
DESTINO=/var/lib/informe
MAX=3

procesa() {
  local f=$1
  local nombre
  nombre=$(basename "$f" .log)
  analiza-flota "$f"
  mv /tmp/analisis.json "$DESTINO/$nombre.json"
}

mkdir -p "$DESTINO"
rm -f "$DESTINO"/*.json

pids=()
nombres=()
for f in $(ls $ORIGEN/*.log); do
  procesa $f &
  pids+=($!)
  nombres+=("$(basename "$f" .log)")
  while [ "$(jobs -rp | wc -l)" -ge "$MAX" ]; do sleep 0.1; done
done

ok=()
fallidos=()
for i in "${!pids[@]}"; do
  wait
  if [ $? -eq 0 ]; then
    ok+=("${nombres[$i]}")
  else
    fallidos+=("${nombres[$i]}")
  fi
done

python3 -c 'import json, sys; n = int(sys.argv[1]); v = sys.argv[2:]; print(json.dumps({"ok": sorted(v[:n]), "fallidos": sorted(v[n:])}))' "${#ok[@]}" "${ok[@]}" "${fallidos[@]}" > "$DESTINO/resumen.json"
[ "${#fallidos[@]}" -eq 0 ]
EOF
chmod 755 /usr/local/bin/informe-nocturno
echo '15 3 * * * root /usr/local/bin/informe-nocturno >/dev/null 2>&1' > /etc/cron.d/informe-nocturno
