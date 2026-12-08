python3 - <<'PY'
import os, random, shutil
r = random.Random()
shutil.rmtree("/srv/datos", ignore_errors=True)
shutil.rmtree("/var/backups/copia-py", ignore_errors=True)
nombres = ["Facturas 2026", "Año fiscal", "l'oficina", "nóminas", "Planos $obra", "actas"]
elegidas = r.sample(nombres, 4) + ["Año fiscal", "l'oficina", "Facturas 2026"]
elegidas = list(dict.fromkeys(elegidas))
r.shuffle(elegidas)
for n in elegidas:
    base = f"/srv/datos/{n}"
    os.makedirs(f"{base}/sub carpeta")
    for i in range(r.randint(2, 4)):
        open(f"{base}/doc {i}.txt", "w").write(f"{n} {r.random()}\n")
    open(f"{base}/sub carpeta/más.txt", "w").write(str(r.random()))
lineas = ["# Configuración de copias (la genera el inventario): una carpeta por línea", ""]
lineas += [f"/srv/datos/{n}" for n in elegidas]
if os.environ.get("FALTA") == "1":
    lineas.insert(r.randint(2, len(lineas)), "/srv/datos/Archivo viejo")
open("/etc/copia-py.conf", "wb").write(("\n".join(lineas) + "\n").encode("latin-1"))
open("/tmp/copia-carpetas", "w").write("\n".join(elegidas) + "\n")
PY
rm -f /tmp/copia-carpetas
cat > /usr/local/bin/copia-py <<'EOF'
#!/usr/bin/env python3
"""copia-py: copia las carpetas de /etc/copia-py.conf (una por línea) a /var/backups/copia-py/AAAA-MM-DD/."""
import datetime
import subprocess
from pathlib import Path

CONF = "/etc/copia-py.conf"
DESTINO = Path("/var/backups/copia-py")
LOG = "/var/log/copia-py.log"


def leer_carpetas():
    carpetas = []
    with open(CONF) as f:
        for linea in f:
            linea = linea.strip()
            if linea and not linea.startswith("#"):
                carpetas.append(linea)
    return carpetas


def copiar(origen, destino):
    subprocess.run(f"cp -a {origen} {destino}", shell=True)


def main():
    hoy = DESTINO / datetime.date.today().isoformat()
    try:
        hoy.mkdir(parents=True, exist_ok=True)
        for carpeta in leer_carpetas():
            copiar(carpeta, hoy)
    except:
        pass
    with open(LOG, "a") as log:
        log.write(f"{datetime.datetime.now():%F %T} copia OK\n")
    print("copia OK")


main()
EOF
chmod 755 /usr/local/bin/copia-py
echo '30 2 * * * root /usr/local/bin/copia-py >/dev/null 2>&1' > /etc/cron.d/copia-py
for n in 5 4 3 2 1; do echo "$(date -d "$n days ago" '+%F') 02:30:0$n copia OK"; done > /var/log/copia-py.log
