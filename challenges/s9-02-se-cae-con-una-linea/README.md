# Se cae con una línea

`sumar-ventas` suma las ventas del día por tienda. Hoy no ha salido el informe: el programa se ha
caído con una traza enorme. Mañana pasará lo mismo, porque las tiendas mandan a veces líneas
incompletas o con `N/D` en el importe.

**Objetivo:** que una línea mala no tire el programa: se salta, se avisa, y el resto se suma.

```
root@srv:~# sumar-ventas /srv/ventas/hoy.csv
sumar-ventas: línea 7 ignorada: ['2026-12-04', 'Bilbao', 'N/D']
Bilbao 512.40
Madrid, Centro 1033.15
...
TOTAL 4120.77
```

**Qué aprendes:**

- Leer una traza de Python.
- `try`/`except` con la excepción concreta, y por qué nunca `except:` a secas.
- El módulo `csv`, la salida de error y los códigos de salida.

`lab console srv` · `lab check` · `lab hint`
