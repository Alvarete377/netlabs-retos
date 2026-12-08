# El entorno virtual

Desarrollo ha dejado en `/opt/inventario` la versión nueva del inventario, un servicio en Python que
lee del ERP. En su portátil iba. En el servidor, `inventario.service` no para de caerse, y quien lo
instaló dejó una nota en `/opt/inventario/LEEME.txt`.

**Objetivo:** que el servicio funcione con la librería del ERP instalada como se hace en un servidor
Debian: en un entorno virtual propio, con la versión que pide la aplicación y sin tocar el Python
del sistema.

**Qué aprendes:**

- Qué es PEP 668 y por qué `pip install` falla en Debian 12.
- Entornos virtuales (`venv`), `requirements.txt` e instalar sin Internet (`--no-index --find-links`).
- Ejecutar un servicio systemd con el Python de un entorno virtual.

`lab console srv` · `lab check` · `lab hint`
