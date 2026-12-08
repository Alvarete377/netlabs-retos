mkdir -p /srv/erp /srv/export
python3 - <<'PY'
import random
r = random.Random()
filas = [f"P{r.randint(10000, 99999)},2026-{r.randint(1, 12):02d}-{r.randint(1, 28):02d},{r.randint(5, 900)}.{r.randint(0, 99):02d}"
         for _ in range(r.randint(8, 15))]
open("/srv/erp/pedidos.csv", "w").write("\n".join(filas) + "\n")
open("/tmp/pedidos-esperado", "w").write("\n".join(sorted(filas, key=lambda f: f.split(",")[1])) + "\n")
PY
rm -f /tmp/pedidos-esperado
cat > /usr/local/bin/erp-consulta <<'EOF'
#!/bin/bash
# erp-consulta: saca los pedidos del ERP en CSV (id,fecha,importe). Es lento: tarda unos 2 s.
sleep 2
if [ -e /srv/erp/caido ]; then
  echo "erp-consulta: el ERP no responde" >&2
  exit 1
fi
cat /srv/erp/pedidos.csv
EOF
chmod 755 /usr/local/bin/erp-consulta
cat > /usr/local/bin/exportar-pedidos <<'EOF'
#!/bin/bash
# Exporta los pedidos del ERP a /srv/export/pedidos.csv, ordenados por fecha.
set -euo pipefail
LOCK=/run/exportar-pedidos.lock
TMP=/tmp/exportar-pedidos.$$
if [ -e "$LOCK" ]; then
  echo "ya hay otra exportación en marcha" >&2
  exit 1
fi
touch "$LOCK"
erp-consulta > "$TMP"
sort -t, -k2,2 "$TMP" > /srv/export/pedidos.csv
rm "$TMP" "$LOCK"
echo "exportados $(wc -l < /srv/export/pedidos.csv) pedidos"
EOF
chmod 755 /usr/local/bin/exportar-pedidos
touch /run/exportar-pedidos.lock
for p in 4121 8733 15020; do echo 'P10001,2026-01-01,1.00' > /tmp/exportar-pedidos.$p; done
