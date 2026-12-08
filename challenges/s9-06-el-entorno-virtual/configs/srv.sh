mkdir -p /tmp/erp-src /opt/inventario /etc/inventario
cat > /tmp/erp-src/1.4.2.py <<'EOF'
"""Cliente del ERP de la empresa (versión 1)."""
__version__ = "1.4.2"


def listar_equipos(ruta):
    """Lee el inventario exportado del ERP: una línea 'nombre;tipo;planta' por equipo."""
    equipos = []
    with open(ruta, encoding="utf-8") as f:
        for linea in f:
            linea = linea.strip()
            if linea and not linea.startswith("#"):
                nombre, tipo, planta = linea.split(";")
                equipos.append({"nombre": nombre, "tipo": tipo, "planta": int(planta)})
    return equipos
EOF
cat > /tmp/erp-src/2.0.0.py <<'EOF'
"""Cliente del ERP de la empresa (versión 2: API nueva, incompatible con la 1)."""
__version__ = "2.0.0"


class Equipo:
    def __init__(self, nombre, tipo, planta):
        self.nombre, self.tipo, self.planta = nombre, tipo, int(planta)


def cargar(ruta):
    with open(ruta, encoding="utf-8") as f:
        return [Equipo(*l.strip().split(";")) for l in f if l.strip() and not l.startswith("#")]
EOF
python3 - <<'PY'
import base64, hashlib, os, zipfile
os.makedirs("/srv/paquetes", exist_ok=True)
for ver in ("1.4.2", "2.0.0"):
    di = f"netlabs_erp_cliente-{ver}.dist-info"
    files = {
        "erp_cliente/__init__.py": open(f"/tmp/erp-src/{ver}.py", encoding="utf-8").read(),
        f"{di}/METADATA": f"Metadata-Version: 2.1\nName: netlabs-erp-cliente\nVersion: {ver}\nSummary: Cliente del ERP (paquete interno)\n",
        f"{di}/WHEEL": "Wheel-Version: 1.0\nGenerator: netlabs\nRoot-Is-Purelib: true\nTag: py3-none-any\n",
    }
    record = []
    with zipfile.ZipFile(f"/srv/paquetes/netlabs_erp_cliente-{ver}-py3-none-any.whl", "w") as z:
        for ruta, texto in files.items():
            b = texto.encode()
            z.writestr(ruta, b)
            h = base64.urlsafe_b64encode(hashlib.sha256(b).digest()).rstrip(b"=").decode()
            record.append(f"{ruta},sha256={h},{len(b)}")
        record.append(f"{di}/RECORD,,")
        z.writestr(f"{di}/RECORD", "\n".join(record) + "\n")
PY
rm -rf /tmp/erp-src
id inventario >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin inventario
cat > /opt/inventario/inventario.py <<'EOF'
#!/usr/bin/env python3
"""inventario: cada 5 s vuelca el inventario del ERP en /var/lib/inventario/estado.json."""
import json
import os
import time

import erp_cliente

ENTRADA = "/etc/inventario/equipos.txt"
SALIDA = "/var/lib/inventario/estado.json"

while True:
    equipos = erp_cliente.listar_equipos(ENTRADA)
    datos = {
        "erp_cliente": erp_cliente.__version__,
        "modulo": erp_cliente.__file__,
        "equipos": len(equipos),
        "plantas": sorted({e["planta"] for e in equipos}),
        "generado": int(time.time()),
    }
    with open(SALIDA + ".tmp", "w", encoding="utf-8") as f:
        json.dump(datos, f)
    os.replace(SALIDA + ".tmp", SALIDA)
    time.sleep(5)
EOF
chmod 755 /opt/inventario/inventario.py
echo 'netlabs-erp-cliente==1.4.2' > /opt/inventario/requirements.txt
cat > /opt/inventario/LEEME.txt <<'EOF'
Inventario v3 (equipo de desarrollo)
====================================

Necesita la librería interna del ERP: netlabs-erp-cliente (la versión exacta, en requirements.txt).
Los paquetes internos están en /srv/paquetes: producción no tiene salida a PyPI.

En mi portátil bastaba con:   pip install netlabs-erp-cliente
Aquí da un error de "externally-managed-environment". ¿Alguien de sistemas lo mira?
EOF
python3 - <<'PY'
import json, random
r = random.Random()
n = r.randint(5, 14)
tipos = ["portatil", "sobremesa", "impresora", "switch", "servidor"]
equipos = [(f"eq-{r.randint(100, 999)}-{i}", r.choice(tipos), r.randint(0, 6)) for i in range(n)]
with open("/etc/inventario/equipos.txt", "w", encoding="utf-8") as f:
    f.write("# nombre;tipo;planta (exportado del ERP)\n")
    f.writelines(f"{a};{b};{c}\n" for a, b, c in equipos)
json.dump({"equipos": n, "plantas": sorted({c for _, _, c in equipos})}, open("/tmp/inv-esperado", "w"))
PY
rm -f /tmp/inv-esperado
cat > /etc/systemd/system/inventario.service <<'EOF'
[Unit]
Description=Inventario de equipos (exporta el ERP cada 5 s)
After=network.target

[Service]
User=inventario
StateDirectory=inventario
ExecStart=/usr/bin/python3 -u /opt/inventario/inventario.py
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now inventario >/dev/null 2>&1
