# Lab 3: manipulación de datos (DML)

Ejecuta `1.creacionTablas.sql` con las tablas vacías y después los scripts en orden. Los id que aparecen en los scripts dependen de ese orden.

## Ejercicio 1: inserciones → `2.inserciones.sql`
1. Cuatro usuarios válidos (contraseña de 8 o más caracteres y email único).
2. Un cliente mayor de 14 años.
3. Un cliente de entre 14 y 18 años.
4. Un cliente que no tendrá pedidos.
5. Un empleado.
6. Tipos de producto: Electrónica, Alimentos, Droguería.
7. Productos: Auriculares (Electrónica, 25 €), Vino Tinto (Alimentos, 15 €, no menores), Chocolate (Alimentos, 3,50 €), Cargador USB (Electrónica, 10 €), Whisky (Alimentos, 45 €, no menores).
8. Un pedido para el cliente 1: fecha de hoy, sin envío, "Calle Ejemplo 45", "Entrega urgente".
9. Líneas válidas: producto 1 con 3 uds a 10 €, producto 2 con 5 uds a 15 €.

**Deben fallar:** 150 unidades (CHECK), precio negativo en una línea (CHECK), producto no vendible a un menor (trigger `check_edad_minorista`), producto repetido en el pedido (UNIQUE), contraseña corta (CHECK), cliente menor de 14 (trigger `cliente_edad_minima`) y producto con precio negativo (CHECK).

## Ejercicio 2: actualizaciones → `3.actualizaciones.sql`
Cambiar el nombre de un usuario, el salario de un empleado y el precio de un producto, poner la fecha de envío de un pedido a hoy y asignarle un empleado.
**Deben fallar:** contraseña corta, precio negativo y unidades mayores que 100.

## Ejercicio 3: borrados → `4.borrados.sql`
1. Borrar un tipo de producto sin productos.
2. Borrar un usuario-cliente sin pedidos: su cliente se borra en cascada.
3. **Debe fallar:** borrar un cliente con pedidos (`ON DELETE RESTRICT`).
4. Borrar un empleado con pedidos: su `empleadoId` en Pedidos pasa a NULL (`ON DELETE SET NULL`).

Cada script indica en comentarios el error esperado en cada sentencia que debe fallar.
