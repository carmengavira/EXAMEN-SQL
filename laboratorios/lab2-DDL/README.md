# Lab 2: creación de tablas (DDL)

**Enunciado:** crear la base de datos `tiendaOnline` y sus tablas a partir del modelo relacional (ver [README de laboratorios](../README.md)), con las restricciones como `CHECK` y, cuando un `CHECK` no basta, con triggers.

| Script | Qué hace |
|---|---|
| `1.creacionTablas.sql` | Borra y crea las 7 tablas y los 2 triggers (edad mínima 14 años y menores sin productos restringidos) |
| `2.popularBd.sql` | Datos de prueba |
| `3.excepciones.sql` | Inserción que debe fallar por el trigger de menores |

**Corrección:** en `2.popularBd.sql` el cliente "menor de edad" nacía el 2008-07-15, así que desde julio de 2026 ya tiene 18 años y `3.excepciones.sql` dejaba de fallar. Ahora su fecha es relativa a hoy (16 años).

El ejercicio del gestor de citas de la peluquería no está incluido porque no es de la tienda online.
