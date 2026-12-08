# Servicio de salud

El balanceador nuevo quiere preguntar a cada servidor si está sano antes de mandarle tráfico. Hay que
darle una URL que conteste en JSON, con un código HTTP que diga la verdad.

**Objetivo:** un servicio en Python, `salud.service`, en el puerto 8080:

```
root@srv:~# curl -i http://localhost:8080/salud
HTTP/1.0 200 OK
Content-Type: application/json
...
{"estado": "ok", "disco_libre_pct": 91, "servicios": {"nginx": "active", "cron": "active"}}
```

Si nginx o cron no están `active`, o queda menos de un 10 % de disco, `estado` es `mal` y el código,
503. Tiene que arrancar solo, volver si se cae y no correr como root.

**Qué aprendes:**

- Un servidor HTTP mínimo con `http.server` y respuestas JSON.
- Hablar con el sistema desde Python con `subprocess`.
- Convertir un script en un servicio systemd: usuario propio, reinicio y logs.

`lab console srv` · `lab check` · `lab hint`
