# Laboratorios: tiendaOnline

Laboratorios de IISSI1 (MariaDB + HeidiSQL) sobre la base de datos `tiendaOnline`, resueltos y probados en MariaDB 10.11.

| Carpeta | Tema | Qué hay |
|---|---|---|
| [lab2-DDL](lab2-DDL) | Creación de tablas | Script de tablas comentado, datos de prueba y excepciones |
| [lab3-DML](lab3-DML) | INSERT, UPDATE, DELETE | Los 3 ejercicios resueltos |
| [lab4-Consultas](lab4-Consultas) | SELECT | Todas las consultas, corregidas |
| [lab5-SQL-avanzado](lab5-SQL-avanzado) | Procedimiento, trigger, función, vista | Los 4 ejercicios corregidos, con pruebas |

## Modelo

![Modelo conceptual Tienda Online](modelo/ejemploTienda.svg)

```
Usuario(!id, #email, contraseña, nombre)
Empleado(!id, @usuarioId, salario)
Cliente(!id, @usuarioId, direccionEnvio, codigoPostal, fechaNacimiento)
Pedido(!id, @clienteId, @empleadoId, fechaRealizacion, fechaEnvio, direccionEntrega, comentarios)
LineaPedido(!id, #(@pedidoId, @productoId), unidades, precioUnitario)
Producto(!id, nombre, descripción, precioUnitario, @tipoProductoId, puedeVenderseAMenores)
TipoProducto(!id, nombre)
```
`!` clave primaria, `#` única, `@` clave ajena.

Restricciones:
1. La contraseña debe tener al menos 8 caracteres.
2. El cliente debe ser mayor de 14 años.
3. Los clientes menores de 18 años no pueden pedir productos con `puedeVenderseAMenores = FALSE`.
4. Los precios no pueden ser negativos.
5. Las unidades de un producto en un pedido van de 1 a 100.

## Cómo ejecutar

1. Crea la base de datos `tiendaOnline` en HeidiSQL y selecciónala.
2. Abre los scripts de la carpeta en orden (1, 2, 3...) y ejecútalos con F9.
3. Las sentencias marcadas como "DEBE FALLAR" ejecútalas una a una (cursor encima y Ctrl+Mayús+F9), porque HeidiSQL para el script en el primer error.
