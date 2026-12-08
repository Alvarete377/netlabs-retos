mkdir -p /srv/ventas
python3 - <<'PY'
import csv, io, os, random
r = random.Random()
tiendas = ["Bilbao", "Madrid, Centro", "Madrid, Norte", "Sevilla", "Valencia", "Zaragoza"]
malas = os.environ.get("MALAS", "1") == "1"
filas, totales, num_malas = [["fecha", "tienda", "importe"]], {}, []
for _ in range(r.randint(12, 20)):
    t = r.choice(tiendas)
    imp = f"{r.randint(1, 400)}.{r.randint(0, 99):02d}"
    filas.append([f"2026-12-{r.randint(1, 28):02d}", t, imp])
    totales[t] = totales.get(t, 0) + float(imp)
buf = io.StringIO()
csv.writer(buf, lineterminator="\n").writerows(filas)
lineas = buf.getvalue().splitlines()
if malas:
    MALAS = ["2026-12-03,Sevilla", "2026-12-04,Bilbao,N/D", "2026-12-05,Valencia,12.00,extra"]
    for mala in MALAS:
        lineas.insert(r.randint(2, len(lineas)), mala)
    lineas.insert(r.randint(2, len(lineas)), "")
    num_malas = [i + 1 for i, l in enumerate(lineas) if l in MALAS]
open("/tmp/ventas.csv", "w").write("\n".join(lineas) + "\n")
out = [f"{t} {totales[t]:.2f}" for t in sorted(totales)] + [f"TOTAL {sum(totales.values()):.2f}"]
open("/tmp/ventas-esperado", "w").write("\n".join(out) + "\n")
open("/tmp/ventas-malas", "w").write(" ".join(map(str, num_malas)))
PY
mv /tmp/ventas.csv /srv/ventas/hoy.csv; rm -f /tmp/ventas-*
cat > /usr/local/bin/sumar-ventas <<'EOF'
#!/usr/bin/env python3
"""sumar-ventas FICHERO: total de ventas por tienda (CSV con cabecera fecha,tienda,importe)."""
import sys

totales = {}
with open(sys.argv[1]) as f:
    next(f)  # la cabecera
    for linea in f:
        fecha, tienda, importe = linea.strip().split(",")
        totales[tienda] = totales.get(tienda, 0) + float(importe)

for tienda in sorted(totales):
    print(f"{tienda} {totales[tienda]:.2f}")
print(f"TOTAL {sum(totales.values()):.2f}")
EOF
chmod 755 /usr/local/bin/sumar-ventas
