mkdir -p /usr/local/lib/cuotas
CASO=${CASO:-mal} python3 - <<'PY'
import os, random, shutil, subprocess
r = random.Random()
caso = os.environ["CASO"]
shutil.rmtree("/srv/home", ignore_errors=True)
os.makedirs("/srv/home")
nombres = r.sample(["ana", "luis", "marta", "pedro", "sara", "ivan", "elena", "jorge", "lucia", "raul"], 6)
conf, plan = [], {}
for i, u in enumerate(nombres):
    if caso == "mal" and i == 1:
        plan[u] = ("sin", 400)
        conf.append(f"{u} 400")
        continue
    kb = r.randint(40, 160)
    if caso == "mal" and i == 2:
        cuota = kb * 100 // r.randint(300, 400)       # muy por encima: > 255 %
    elif caso == "mal" and i == 4:
        cuota = kb * 100 // r.randint(93, 99)          # por encima del 90 %
    else:
        cuota = kb * 100 // r.randint(20, 80)
    os.makedirs(f"/srv/home/{u}/docs")
    subprocess.run(["dd", "if=/dev/urandom", f"of=/srv/home/{u}/docs/datos.bin", "bs=1K", f"count={kb}"],
                   check=True, capture_output=True)
    plan[u] = ("ok", cuota)
    conf.append(f"{u} {cuota}")
r.shuffle(conf)
open("/etc/cuotas.conf", "w").write("\n".join(conf) + "\n")
out, problemas = [], 0
for linea in conf:
    u = linea.split()[0]
    estado, cuota = plan[u]
    if estado == "sin":
        out.append(f"{u} sin-carpeta"); problemas += 1; continue
    usado = int(subprocess.run(["du", "-sk", f"/srv/home/{u}"], capture_output=True, text=True).stdout.split()[0])
    pct = usado * 100 // cuota
    l = f"{u} {usado} {cuota} {pct}%"
    if pct > 90:
        l += " AVISO"; problemas += 1
    out.append(l)
open("/tmp/cuotas-esperado", "w").write("\n".join(out) + "\n")
open("/tmp/cuotas-rc", "w").write("1" if problemas else "0")
PY
rm -f /tmp/cuotas-esperado /tmp/cuotas-rc
cat > /usr/local/lib/cuotas/comun.sh <<'EOF'
# /usr/local/lib/cuotas/comun.sh: funciones comunes de los scripts de cuotas.

CONF=/etc/cuotas.conf
HOMES=/srv/home

log() {
  echo "[$(date +%T)] $*"
}

# cargar_cuota USUARIO -> deja en CUOTA su cuota en KB (de /etc/cuotas.conf)
cargar_cuota() {
  CUOTA=
  while read -r usuario cuota; do
    if [ "$usuario" = "$1" ]; then
      CUOTA=$cuota
    fi
  done < "$CONF"
}

# uso_kb USUARIO -> KB que ocupa su carpeta. Si no existe, set -e para el script.
uso_kb() {
  log "midiendo $HOMES/$1"
  local kb
  kb=$(du -sk "$HOMES/$1" | cut -f1)
  echo "$kb"
}

# porcentaje USADO CUOTA -> el porcentaje, en el código de salida.
porcentaje() {
  return $(( $1 * 100 / $2 ))
}
EOF
chmod 644 /usr/local/lib/cuotas/comun.sh
cat > /usr/local/bin/informe-cuotas <<'EOF'
#!/bin/bash
# informe-cuotas: una línea por usuario de /etc/cuotas.conf con "usuario usado cuota porcentaje%",
# " AVISO" si pasa del 90 %, o "usuario sin-carpeta". Termina con 1 si hay algún AVISO o sin-carpeta.
set -euo pipefail
source /usr/local/lib/cuotas/comun.sh

problemas=0
for usuario in $(cut -d' ' -f1 "$CONF"); do
  cargar_cuota "$usuario"
  cuota=$CUOTA
  if usado=$(uso_kb "$usuario"); then
    porcentaje "$usado" "$cuota" && pct=$? || pct=$?
    linea="$usuario $usado $cuota $pct%"
    if [ "$pct" -gt 90 ]; then
      linea="$linea AVISO"
      problemas=$((problemas + 1))
    fi
    echo "$linea"
  else
    echo "$usuario sin-carpeta"
    problemas=$((problemas + 1))
  fi
done
[ "$problemas" -eq 0 ]
EOF
chmod 755 /usr/local/bin/informe-cuotas
