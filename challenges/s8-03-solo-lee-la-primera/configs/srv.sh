mkdir -p /etc/revisar
TODOS=${TODOS:-0} python3 - <<'PY'
import os, random, shutil
r = random.Random()
shutil.rmtree("/srv/red", ignore_errors=True)
os.makedirs("/srv/red")
nombres = r.sample(["web1", "web2", "bd1", "bd2", "correo", "ldap", "nas", "proxy", "dns1", "dns2", "vpn", "git"], r.randint(6, 9))
todos = os.environ["TODOS"] == "1"
lineas, salida, caidos = ["# servidores a revisar (nombre puerto)"], [], 0
for i, n in enumerate(nombres):
    puerto = r.choice([22, 80, 443, 389, 5432, 25])
    if i == 3:
        lineas.append("")
    if i == 5:
        lineas.append("# los de abajo son de la sede nueva")
    lineas.append(f"{n} {puerto}")
    vivo = todos or r.random() < 0.6 or i == 0
    if not todos and i == len(nombres) - 1:
        vivo = False          # el último (el de la línea sin salto) siempre caído
    if vivo:
        open(f"/srv/red/{n}.{puerto}", "w").close()
    else:
        caidos += 1
    salida.append(f"{n}: {'OK' if vivo else 'CAIDO'}")
open("/etc/revisar/servidores.txt", "w").write("\n".join(lineas))  # sin salto de línea al final
open("/tmp/revisar-esperado", "w").write("\n".join(salida + [f"caídos: {caidos}"]) + "\n")
open("/tmp/revisar-rc", "w").write("0" if caidos == 0 else "1")
PY
rm -f /tmp/revisar-esperado /tmp/revisar-rc
cat > /usr/local/bin/sondear <<'EOF'
#!/bin/bash
# sondear NOMBRE PUERTO: comprueba si un servidor responde en ese puerto (0 = sí).
# Como ssh, lee la entrada estándar por si le pasas órdenes: si no es una terminal, se la lee entera.
[ -t 0 ] || cat > /dev/null
[ -e "/srv/red/$1.$2" ]
EOF
chmod 755 /usr/local/bin/sondear
cat > /usr/local/bin/revisar-servidores <<'EOF'
#!/bin/bash
# revisar-servidores: lee /etc/revisar/servidores.txt (una línea "nombre puerto" por servidor; # = comentario)
# y dice cuáles responden. Termina con 1 si hay alguno caído.
LISTA=/etc/revisar/servidores.txt
caidos=0
grep -v '^#' "$LISTA" | while read nombre puerto; do
  if sondear "$nombre" "$puerto"; then
    echo "$nombre: OK"
  else
    echo "$nombre: CAIDO"
    caidos=$((caidos + 1))
  fi
done
echo "caídos: $caidos"
[ "$caidos" -eq 0 ]
EOF
chmod 755 /usr/local/bin/revisar-servidores
