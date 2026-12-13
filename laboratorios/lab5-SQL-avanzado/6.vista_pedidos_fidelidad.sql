-- =====================================================================
-- LAB 5 - Ejercicio 4: vista VistaPedidosFidelidad
-- Ejecutar DESPUÉS de 5.funcion_calcular_fidelidad_cliente.sql (la vista
-- usa la función).
--
-- Correcciones respecto a la solución del README:
--  * MONTH(CURDATE()) - 1 falla en enero. Se usa un rango de fechas: desde
--    el día 1 del mes anterior hasta el día 1 del mes actual (sin incluir).
--  * Las condiciones de fecha van en el ON del LEFT JOIN (no en el WHERE)
--    para que los clientes sin pedidos el mes pasado salgan con 0.
-- =====================================================================

CREATE OR REPLACE VIEW VistaPedidosFidelidad AS
SELECT
    c.id                                   AS clienteId,
    u.nombre                               AS nombreCliente,
    u.email                                AS emailCliente,
    COUNT(DISTINCT p.id)                   AS pedidosUltimoMes,
    COALESCE(SUM(lp.unidades * lp.precio), 0) AS facturacionUltimoMes,
    calcular_fidelidad_cliente(c.id)       AS indiceFidelidad   -- índice histórico total
FROM Clientes c
JOIN Usuarios u ON c.usuarioId = u.id
LEFT JOIN Pedidos p
       ON p.clienteId = c.id
      AND p.fechaRealizacion >= DATE_FORMAT(CURDATE(), '%Y-%m-01') - INTERVAL 1 MONTH
      AND p.fechaRealizacion <  DATE_FORMAT(CURDATE(), '%Y-%m-01')
LEFT JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY c.id, u.nombre, u.email;


-- =====================================================================
-- PRUEBAS (vacían las tablas)
-- =====================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE LineasPedido; TRUNCATE TABLE Pedidos; TRUNCATE TABLE Productos;
TRUNCATE TABLE TiposProducto; TRUNCATE TABLE Clientes; TRUNCATE TABLE Empleados;
TRUNCATE TABLE Usuarios;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Usuarios (email, contraseña, nombre) VALUES
('juan@example.com', 'password123', 'Juan'),
('ana@example.com',  'password123', 'Ana'),
('luis@example.com', 'password123', 'Luis');

INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(1, 'Calle A', '41001', '1990-01-01'),
(2, 'Calle B', '41002', '1992-02-02'),
(3, 'Calle C', '41003', '1994-03-03');

INSERT INTO TiposProducto (nombre) VALUES ('General');
INSERT INTO Productos (nombre, descripción, precio, tipoProductoId, puedeVenderseAMenores) VALUES
('Producto 100', NULL, 100.00, 1, TRUE),
('Producto 50',  NULL,  50.00, 1, TRUE);

-- Fecha "segura" del mes anterior: día 15 del mes pasado
INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, clienteId) VALUES
(DATE_FORMAT(CURDATE(), '%Y-%m-15') - INTERVAL 1 MONTH, 'Calle A', 1),  -- 1 Juan, mes pasado
(DATE_FORMAT(CURDATE(), '%Y-%m-15') - INTERVAL 1 MONTH, 'Calle A', 1),  -- 2 Juan, mes pasado
(DATE_FORMAT(CURDATE(), '%Y-%m-01'),                    'Calle A', 1),  -- 3 Juan, ESTE mes (no cuenta)
(DATE_FORMAT(CURDATE(), '%Y-%m-15') - INTERVAL 1 MONTH, 'Calle B', 2);  -- 4 Ana, mes pasado
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 1, 3, 100.00),   -- 300
(1, 2, 2,  50.00),   -- 100
(2, 1, 1, 100.00),   -- 100  -> Juan mes pasado: 2 pedidos, 500 €
(3, 1, 2, 100.00),   -- 200  (este mes)
(4, 2, 4,  50.00);   -- 200  -> Ana mes pasado: 1 pedido, 200 €

-- Esperado:
--  Juan: 2 pedidos, 500.00 €, índice = 3*0.5 + 700*0.05 = 36.50
--  Ana:  1 pedido,  200.00 €, índice = 1*0.5 + 200*0.05 = 10.50
--  Luis: 0 pedidos,   0.00 €, índice = 0.00
SELECT * FROM VistaPedidosFidelidad ORDER BY facturacionUltimoMes DESC;
