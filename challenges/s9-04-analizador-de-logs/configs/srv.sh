mkdir -p /var/log/app
python3 - <<'PY'
import random
r = random.Random()
modulos = r.sample(["pagos", "usuarios", "correo", "informes", "api", "cache", "busqueda", "facturas", "login"], 7)
pesos = {m: r.randint(1, 9) for m in modulos}
pesos[modulos[0]] = pesos[modulos[1]]          # un empate, para comprobar el orden alfabético
lineas = []
for m, n in pesos.items():
    for nivel, k in [("ERROR", n), ("WARNING", r.randint(1, 8)), ("INFO", r.randint(2, 10)), ("DEBUG", r.randint(0, 4))]:
        for _ in range(k):
            lineas.append(f"2026-12-08T{r.randint(0, 23):02d}:{r.randint(0, 59):02d}:{r.randint(0, 59):02d} {nivel} [{m}] evento {r.randint(1, 9999)}")
r.shuffle(lineas)
for basura in ["Traceback (most recent call last):", '  File "/opt/app/main.py", line 12, in <module>',
               "--- reinicio del servicio ---", ""]:
    lineas.insert(r.randint(0, len(lineas)), basura)
open("/tmp/app.log", "w").write("\n".join(lineas) + "\n")
PY
mv /tmp/app.log /var/log/app/app.log
