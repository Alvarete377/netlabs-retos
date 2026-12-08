# Basura en /tmp

La exportación de pedidos del ERP lleva días sin hacerse. Cada vez que alguien la lanza dice que «ya
hay otra exportación en marcha». Y en /tmp aparecen ficheros `exportar-pedidos.NNNN` que nadie sabe
de dónde salen.

**Objetivo:** que `exportar-pedidos` vuelva a funcionar y que, falle lo que falle (el ERP se cae, alguien
lo para con Ctrl+C o con `kill`), no vuelva a dejar basura ni el cerrojo puesto.

**Qué aprendes:**

- Por qué la limpieza "al final del script" no se ejecuta cuando algo falla.
- `trap` con EXIT, INT y TERM, y los códigos de salida 130 y 143.
- Temporales con `mktemp`.

`lab console srv` · `lab check` · `lab hint`
