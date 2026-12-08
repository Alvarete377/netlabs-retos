# La biblioteca

El compañero que se fue dejó los scripts de cuotas "bien organizados": una biblioteca de funciones
en `/usr/local/lib/cuotas/comun.sh` y el informe, `informe-cuotas`, que la carga con `source`. Desde
que lo pasaron a este servidor, el informe revienta. Y según el histórico, cuando funcionaba
tampoco avisaba de un usuario que ocupaba el triple de su cuota.

**Objetivo:** que `informe-cuotas` saque el informe bien para cualquier lista de usuarios:

```
root@srv:~# informe-cuotas
marta 84 280 30%
pedro sin-carpeta
luis 132 38 347% AVISO
...
```

**Qué aprendes:**

- Funciones que devuelven datos (`echo` + `$( )`) frente a `return` (sólo estado, 0-255).
- `local` y por qué una función puede pisar tus variables.
- Logs a la salida de error y las excepciones de `set -e`.

`lab console srv` · `lab check` · `lab hint`
