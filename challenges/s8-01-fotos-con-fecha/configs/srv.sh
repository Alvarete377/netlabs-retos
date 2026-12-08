D=/srv/fotos
rm -rf "$D"; mkdir -p "$D"
D="$D" python3 - <<'PY'
import os, random
r = random.Random()
d = os.environ["D"]
exts = ["JPG", "jpg", "Jpg", "JPEG", "jpeg"]
esperado = []
usados = set()
for _ in range(r.randint(6, 9)):
    while True:
        y, m, dd = r.randint(2019, 2026), r.randint(1, 12), r.randint(1, 28)
        hh, mi, ss = r.randint(0, 23), r.randint(0, 59), r.randint(0, 59)
        stamp = f"{y}{m:02d}{dd:02d}_{hh:02d}{mi:02d}{ss:02d}"
        if stamp not in usados:
            usados.add(stamp)
            break
    nombre = f"IMG_{stamp}.{r.choice(exts)}"
    open(os.path.join(d, nombre), "w").write(nombre + "\n")
    esperado.append(f"./{y}/{m:02d}/{y}-{m:02d}-{dd:02d}_{hh:02d}-{mi:02d}-{ss:02d}.jpg|{nombre}")
for nombre in ["notas.txt", "IMG_sin_fecha.jpg", "VID_20240101_101010.mp4", "IMG_20241301.jpg"]:
    open(os.path.join(d, nombre), "w").write(nombre + "\n")
    esperado.append(f"./{nombre}|{nombre}")
open("/tmp/fotos-esperado", "w").write("\n".join(sorted(esperado)) + "\n")
PY
rm -f /tmp/fotos-esperado
