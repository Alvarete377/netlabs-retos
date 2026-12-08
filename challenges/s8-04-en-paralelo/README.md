# En paralelo

Cada noche hay que procesar los lotes de la lista con `tarea ID`. Uno detrás de otro tarda demasiado,
pero lanzarlos todos a la vez tumba la base de datos. Lo razonable: unos pocos a la vez.

**Objetivo:** `/usr/local/bin/lanzar-tareas [-j N] FICHERO`, que ejecute `tarea` para cada ID del
fichero con como mucho N a la vez (4 por defecto) y, al final, diga cómo fue cada una en el orden
del fichero:

```
root@srv:~# lanzar-tareas /srv/tareas/ejemplo.txt
512 ok
137 fallo
...
```

**Qué aprendes:**

- Trabajos en segundo plano: `&`, `$!`, `jobs`, `wait` y `wait -n`.
- Limitar la concurrencia y recoger el resultado de cada trabajo.
- Por qué un trabajo en segundo plano no puede cambiar tus variables.

`lab console srv` · `lab check` · `lab hint`
