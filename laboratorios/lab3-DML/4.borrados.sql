-- =====================================================================
-- LAB 3 - DML | Ejercicio 3: Borrados
-- Ejecutar DESPUÉS de 3.actualizaciones.sql
-- =====================================================================

-- 1. Borrar un tipo de producto sin productos asociados ('Droguería')
DELETE FROM TiposProducto WHERE nombre = 'Droguería';

-- 2. Borrado en cascada: borrar el usuario 3 (Lucía), que es el cliente 3
--    y NO tiene pedidos. Clientes.usuarioId tiene ON DELETE CASCADE, así
--    que su fila de Clientes desaparece también.
SELECT * FROM Clientes WHERE usuarioId = 3;    -- antes: 1 fila
DELETE FROM Usuarios WHERE id = 3;
SELECT * FROM Clientes WHERE usuarioId = 3;    -- después: 0 filas

-- 3. DEBE FALLAR: el cliente 1 tiene pedidos y Pedidos.clienteId es
--    ON DELETE RESTRICT.
-- Error esperado: Cannot delete or update a parent row: a foreign key constraint fails
DELETE FROM Clientes WHERE id = 1;

-- 4. Borrar el empleado 1, que gestiona el pedido 1.
--    Pedidos.empleadoId es ON DELETE SET NULL -> el pedido se queda sin empleado.
SELECT id, empleadoId FROM Pedidos WHERE id = 1;   -- antes: empleadoId = 1
DELETE FROM Empleados WHERE id = 1;
SELECT id, empleadoId FROM Pedidos WHERE id = 1;   -- después: empleadoId = NULL
-- (El usuario 4 sigue existiendo en Usuarios: la cascada va de Usuarios
--  a Empleados, no al revés.)
