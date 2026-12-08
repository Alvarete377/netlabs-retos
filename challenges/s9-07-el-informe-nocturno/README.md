# El informe nocturno

Cada noche, `informe-nocturno` (bash) pasa los logs de la flota por `analiza-flota` (Python), tres a
la vez, y deja un JSON por servidor en `/var/lib/informe` y un `resumen.json`. Según el resumen, todo
va siempre bien. Pero el panel enseña servidores con cifras de otros, faltan servidores que sí tienen
log, y el disco de la base de datos lleva una semana dando errores sin que nadie se haya enterado.

**Objetivo:** que el informe diga la verdad: cada servidor con sus cifras, los fallos como fallos y el
código de salida correcto, sin perder el paralelismo.

**Qué aprendes:**

- El contrato entre programas: código de salida, stdout para los datos y stderr para los avisos.
- Procesos en paralelo que comparten ficheros: carreras y temporales propios.
- `wait "$pid"`, el estado de las funciones de bash y los nombres con espacios.

`lab console srv` · `lab check` · `lab hint`
