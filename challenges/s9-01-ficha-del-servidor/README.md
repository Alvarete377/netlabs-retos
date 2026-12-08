# La ficha del servidor

El inventario de la empresa quiere una ficha de cada servidor en JSON para guardarla sin tener que
parsear la salida de cinco órdenes distintas. Toca hacerlo en Python.

**Objetivo:** `/usr/local/bin/ficha`, en Python, que saque algo así:

```
root@srv:~# ficha
{
  "hostname": "srv",
  "kernel": "6.6.87.2-microsoft-standard-WSL2",
  "python": "3.11.2",
  "memoria_mb": 7845,
  "disco_libre_pct": 91,
  "procesos": 23
}
```

**Qué aprendes:**

- Un script de Python ejecutable: shebang, `if __name__ == "__main__"`.
- Sacar datos del sistema con la biblioteca estándar y de `/proc`.
- JSON para que la salida la lean otras herramientas.

`lab console srv` · `lab check` · `lab hint`
