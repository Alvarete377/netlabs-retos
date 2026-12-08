# El analizador de logs

Cuando la aplicación falla, el equipo de guardia quiere saber en segundos qué módulo está soltando más
errores. Hasta ahora era un `grep | awk | sort | uniq` distinto cada vez. Toca una herramienta de
verdad, con opciones y una salida que otros programas puedan leer.

**Objetivo:** `/usr/local/bin/analiza-log` en Python:

```
root@srv:~# analiza-log --top 3 /var/log/app/app.log
[{"modulo": "pagos", "veces": 9}, {"modulo": "api", "veces": 7}, {"modulo": "login", "veces": 7}]
root@srv:~# analiza-log --nivel WARNING --formato csv --top 2 /var/log/app/app.log
modulo,veces
correo,8
cache,6
```

**Qué aprendes:**

- Herramientas de línea de órdenes con `argparse`.
- Expresiones regulares (`re`) y `collections.Counter`.
- Salida JSON y CSV, y la entrada estándar con `-`.

`lab console srv` · `lab check` · `lab hint`
