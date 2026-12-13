-- =====================================================================
-- LAB 3 - DML | Ejercicio 1: Inserciones
-- Ejecutar DESPUÉS de 1.creacionTablas.sql, con las tablas VACÍAS
-- (así los id generados por AUTO_INCREMENT empiezan en 1 y coinciden
-- con los que se usan abajo).
-- =====================================================================

-- 1. Cuatro usuarios válidos (contraseña >= 8 caracteres, email único)
INSERT INTO Usuarios (email, contraseña, nombre) VALUES
('ana@example.com',    'anaPass123',    'Ana López'),      -- id 1 -> cliente adulto
('pablo@example.com',  'pabloPass123',  'Pablo Ruiz'),     -- id 2 -> cliente menor (14-18)
('lucia@example.com',  'luciaPass123',  'Lucía Gómez'),    -- id 3 -> cliente sin pedidos
('marcos@example.com', 'marcosPass123', 'Marcos Pérez');   -- id 4 -> empleado

-- 2. Cliente mayor de 14 años (adulto)
INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(1, 'Calle Ejemplo 45', '41001', '1995-04-12');            -- cliente id 1

-- 3. Cliente entre 14 y 18 años.
-- NOTA: uso una fecha relativa a hoy (16 años) para que siga siendo
-- menor de edad aunque el script se ejecute otro año. Con una fecha fija
-- (p. ej. '2008-07-15', como en 2.popularBd.sql del lab2) el cliente
-- acaba cumpliendo 18 y el trigger de menores deja de saltar.
INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(2, 'Avenida Sur 12', '41002', DATE_SUB(CURDATE(), INTERVAL 16 YEAR)); -- cliente id 2

-- 4. Cliente que no tendrá ningún pedido (se usa en el ejercicio 3)
INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(3, 'Plaza Mayor 3', '41003', '2000-09-30');               -- cliente id 3

-- 5. Empleado
INSERT INTO Empleados (usuarioId, salario) VALUES
(4, 1800.00);                                              -- empleado id 1

-- 6. Tipos de producto
INSERT INTO TiposProducto (nombre) VALUES
('Electrónica'),   -- id 1
('Alimentos'),     -- id 2
('Droguería');     -- id 3 (se queda sin productos: se borra en el ejercicio 3)

-- 7. Productos
INSERT INTO Productos (nombre, descripción, precio, tipoProductoId, puedeVenderseAMenores) VALUES
('Auriculares',  'Auriculares con cable',    25.00, 1, TRUE),   -- id 1
('Vino Tinto',   'Botella de vino tinto',    15.00, 2, FALSE),  -- id 2 (no menores)
('Chocolate',    'Tableta de chocolate',      3.50, 2, TRUE),   -- id 3
('Cargador USB', 'Cargador USB 2A',          10.00, 1, TRUE),   -- id 4
('Whisky',       'Botella de whisky',        45.00, 2, FALSE);  -- id 5 (no menores)

-- 8. Nuevo pedido para el cliente 1 (fecha de hoy, sin fecha de envío)
INSERT INTO Pedidos (fechaRealizacion, fechaEnvio, direccionEntrega, comentarios, clienteId) VALUES
(CURDATE(), NULL, 'Calle Ejemplo 45', 'Entrega urgente', 1);  -- pedido id 1

-- 9. Líneas de pedido válidas para el pedido 1
-- (el cliente 1 es mayor de edad, así que puede comprar Vino Tinto)
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 1, 3, 10.00),
(1, 2, 5, 15.00);


-- =====================================================================
-- INSERCIONES QUE DEBEN FALLAR
-- En HeidiSQL ejecútalas UNA A UNA (cursor encima + Ctrl+Mayús+F9,
-- "Ejecutar sentencia actual"), porque al primer error se para el script.
-- =====================================================================

-- 10. unidades fuera de rango (CHECK unidades > 0 AND unidades <= 100)
-- Error esperado: CONSTRAINT `LineasPedido.unidades` failed
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 3, 150, 20.00);

-- 11. precio negativo en una línea (CHECK precio >= 0)
-- Error esperado: CONSTRAINT `LineasPedido.precio` failed
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 3, 1, -5.00);

-- 12. Producto no vendible a menores para un cliente menor (trigger check_edad_minorista)
-- Primero se crea el pedido (esto SÍ funciona) -> pedido id 2 del cliente 2 (menor)
INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, comentarios, clienteId) VALUES
(CURDATE(), 'Avenida Sur 12', 'Pedido de un menor', 2);
-- y luego la línea con Vino Tinto (id 2). Error esperado:
-- 'El cliente debe tener al menos 18 años para comprar este producto.'
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(2, 2, 1, 15.00);

-- 13. Producto repetido en el mismo pedido (UNIQUE(pedidoId, productoId))
-- Error esperado: Duplicate entry '1-1' for key 'pedidoId'
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 1, 2, 10.00);

-- 14. Contraseña de menos de 8 caracteres (CHECK CHAR_LENGTH(contraseña) >= 8)
-- Error esperado: CONSTRAINT `Usuarios.contraseña` failed
INSERT INTO Usuarios (email, contraseña, nombre) VALUES
('corta@example.com', '1234', 'Contraseña Corta');

-- 15. Cliente menor de 14 años (trigger cliente_edad_minima)
-- Error esperado: 'El cliente debe tener más de 14 años.'
INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(3, 'Calle Niño 1', '41004', DATE_SUB(CURDATE(), INTERVAL 10 YEAR));

-- 16. Producto con precio negativo (CHECK precio >= 0)
-- Error esperado: CONSTRAINT `Productos.precio` failed
INSERT INTO Productos (nombre, descripción, precio, tipoProductoId, puedeVenderseAMenores) VALUES
('Producto Erróneo', 'Precio negativo', -1.00, 1, TRUE);
