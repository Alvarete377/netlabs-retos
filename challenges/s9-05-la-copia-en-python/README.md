# La copia en Python

Alguien reescribió la copia nocturna en Python «para que fuera más robusta». Cada noche apunta
`copia OK` en el log. Hoy han necesitado una factura de la copia… y `/var/backups/copia-py` está
vacío.

**Objetivo:** que `copia-py` copie de verdad todas las carpetas de `/etc/copia-py.conf`, y que cuando
algo falle lo diga: por la salida de error, en el log y con el código de salida.

**Qué aprendes:**

- Por qué `except: pass` es el peor error de un script de sistemas.
- Codificaciones: UTF-8, latin-1 y `UnicodeDecodeError`.
- `subprocess` sin shell, `check=True` y `CalledProcessError`.

`lab console srv` · `lab check` · `lab hint`
