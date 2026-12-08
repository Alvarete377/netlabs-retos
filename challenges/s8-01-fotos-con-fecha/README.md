# Fotos con fecha

Del móvil de la empresa llegan cientos de fotos de las obras con nombres como
`IMG_20240105_183012.JPG`. Nadie encuentra nada. Toca ordenarlas por año y mes con un nombre legible:

```
IMG_20240105_183012.JPG   ->   2024/01/2024-01-05_18-30-12.jpg
```

**Objetivo:** `/usr/local/bin/ordenar-fotos CARPETA`, que lo haga dentro de esa carpeta. Lo que no
sea una foto con ese patrón se queda donde está. Tienes un ejemplo en `/srv/fotos`.

**Qué aprendes:**

- Expansión de parámetros: prefijos, sufijos, subcadenas y mayúsculas/minúsculas sin `sed` ni `cut`.
- Validar con `[[ =~ ]]` antes de tocar nada.
- `nullglob` y `mv -n --`.

`lab console srv` · `lab check` · `lab hint`
