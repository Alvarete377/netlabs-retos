mkdir -p /srv/tareas
TODAS=${TODAS:-0} python3 - <<'PY'
import os, random
r = random.Random()
ids = r.sample(range(100, 999), 10)
fallan = [] if os.environ["TODAS"] == "1" else r.sample(ids, 3)
open("/tmp/tareas.txt", "w").write("\n".join(map(str, ids)) + "\n")
open("/srv/tareas/fallan", "w").write("".join(f"{i}\n" for i in fallan))
open("/tmp/tareas-esperado", "w").write("".join(f"{i} {'fallo' if i in fallan else 'ok'}\n" for i in ids))
PY
rm -rf /run/tareas
cp /tmp/tareas.txt /srv/tareas/ejemplo.txt; rm -f /tmp/tareas.txt /tmp/tareas-esperado
cat > /usr/local/bin/tarea <<'EOF'
#!/bin/bash
# tarea ID: procesa un lote. Tarda unos 2 s y escribe su progreso por la salida estándar.
# Sale con 0 si el lote va bien y con otro código si falla.
id=${1:?uso: tarea ID}
d=/run/tareas
mkdir -p "$d"
( flock 9
  n=$(( $(cat "$d/activas" 2>/dev/null || echo 0) + 1 ))
  echo "$n" > "$d/activas"
  [ "$n" -gt "$(cat "$d/max" 2>/dev/null || echo 0)" ] && echo "$n" > "$d/max"
) 9> "$d/.lock"
echo "lote $id: procesando..."
sleep 2
( flock 9; echo $(( $(cat "$d/activas") - 1 )) > "$d/activas" ) 9> "$d/.lock"
if grep -qx -- "$id" /srv/tareas/fallan 2>/dev/null; then
  echo "lote $id: ERROR"
  exit 3
fi
echo "lote $id: terminado"
EOF
chmod 755 /usr/local/bin/tarea
