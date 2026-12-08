# Sólo lee la primera

`revisar-servidores` comprueba cada mañana que los servidores de la lista responden. Lleva semanas
diciendo que sólo hay uno… y que no hay ninguno caído, aunque ayer `correo` estuvo dos horas sin
responder y nadie se enteró.

**Objetivo:** que revise todos los servidores de `/etc/revisar/servidores.txt`, cuente bien los
caídos y termine con código 1 si hay alguno.

```
root@srv:~# revisar-servidores
web1: OK
bd1: CAIDO
...
caídos: 2
```

**Qué aprendes:**

- Por qué una orden dentro de `while read` puede comerse el resto del fichero.
- La última línea sin salto de línea y `read -r`.
- Tuberías y subshells: por qué una variable "se borra" al salir del bucle.

`lab console srv` · `lab check` · `lab hint`
