-- =====================================================================
-- LAB 3 - DML | Ejercicio 2: Actualizaciones
-- Ejecutar DESPUÉS de 2.inserciones.sql
-- Consejo: antes de un UPDATE prueba el WHERE con un SELECT.
-- =====================================================================

-- 1. Cambiar el nombre de un usuario
UPDATE Usuarios SET nombre = 'Ana María López' WHERE id = 1;

-- 2. Subir un 5 % el salario del empleado 1
UPDATE Empleados SET salario = salario * 1.05 WHERE id = 1;

-- 3. Nuevo precio (positivo) para un producto
UPDATE Productos SET precio = 27.50 WHERE nombre = 'Auriculares';

-- 4. Poner como fecha de envío del pedido 1 la fecha actual
UPDATE Pedidos SET fechaEnvio = CURDATE() WHERE id = 1;

-- 5. Asignar el empleado que gestiona el pedido 1
UPDATE Pedidos SET empleadoId = 1 WHERE id = 1;

-- Comprobación
SELECT * FROM Pedidos WHERE id = 1;


-- =====================================================================
-- ACTUALIZACIONES QUE DEBEN FALLAR (ejecutar una a una)
-- =====================================================================

-- 6. Contraseña de menos de 8 caracteres
-- Error esperado: CONSTRAINT `Usuarios.contraseña` failed
UPDATE Usuarios SET contraseña = 'abc' WHERE id = 1;

-- 7. Precio negativo
-- Error esperado: CONSTRAINT `Productos.precio` failed
UPDATE Productos SET precio = -10.00 WHERE id = 1;

-- 8. Unidades fuera de rango (> 100)
-- Error esperado: CONSTRAINT `LineasPedido.unidades` failed
UPDATE LineasPedido SET unidades = 150 WHERE pedidoId = 1 AND productoId = 1;
