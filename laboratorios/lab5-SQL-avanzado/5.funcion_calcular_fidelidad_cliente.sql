-- =====================================================================
-- LAB 5 - Ejercicio 3: función calcular_fidelidad_cliente
-- Índice = (nº de pedidos * 0.5) + (gasto total * 0.05)
-- Ejecutar DESPUÉS de 1.creacionTablas.sql
--
-- Corrección respecto a la solución del README:
--  * El parámetro se llamaba clienteId, igual que la columna de Pedidos.
--    En "WHERE clienteId = clienteId" MariaDB usa el PARÁMETRO en los dos
--    lados -> siempre cierto -> contaba los pedidos y el gasto de TODOS los
--    clientes. Se renombra a p_clienteId.
--  * Se añade READS SQL DATA (la función lee tablas). DETERMINISTIC se
--    mantiene porque lo pide el enunciado, aunque en rigor el resultado
--    cambia si cambian los datos.
-- =====================================================================

DELIMITER //

CREATE OR REPLACE FUNCTION calcular_fidelidad_cliente(p_clienteId INT)
RETURNS DECIMAL(10, 2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_numPedidos INT DEFAULT 0;
    DECLARE v_gasto      DECIMAL(10, 2) DEFAULT 0;

    SELECT COUNT(*) INTO v_numPedidos
    FROM Pedidos
    WHERE clienteId = p_clienteId;

    -- Regla 1: sin pedidos, índice 0
    IF v_numPedidos = 0 THEN
        RETURN 0;
    END IF;

    SELECT COALESCE(SUM(lp.unidades * lp.precio), 0) INTO v_gasto
    FROM LineasPedido lp
    JOIN Pedidos p ON lp.pedidoId = p.id
    WHERE p.clienteId = p_clienteId;

    RETURN (v_numPedidos * 0.5) + (v_gasto * 0.05);
END //

DELIMITER ;


-- =====================================================================
-- PRUEBAS (vacían las tablas)
-- =====================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE LineasPedido; TRUNCATE TABLE Pedidos; TRUNCATE TABLE Productos;
TRUNCATE TABLE TiposProducto; TRUNCATE TABLE Clientes; TRUNCATE TABLE Empleados;
TRUNCATE TABLE Usuarios;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Usuarios (email, contraseña, nombre) VALUES
('juan@example.com',  'password123', 'Juan'),
('ana@example.com',   'password123', 'Ana'),
('luis@example.com',  'password123', 'Luis');

INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(1, 'Calle A', '41001', '1990-01-01'),
(2, 'Calle B', '41002', '1992-02-02'),
(3, 'Calle C', '41003', '1994-03-03');   -- sin pedidos

INSERT INTO TiposProducto (nombre) VALUES ('General');
INSERT INTO Productos (nombre, descripción, precio, tipoProductoId, puedeVenderseAMenores) VALUES
('Producto 100', NULL, 100.00, 1, TRUE),
('Producto 50',  NULL,  50.00, 1, TRUE);

-- Juan: 3 pedidos, gasto 1200 €  -> 3*0.5 + 1200*0.05 = 1.5 + 60 = 61.50
-- Ana:  1 pedido,  gasto 100 €   -> 0.5 + 5 = 5.50
INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, clienteId) VALUES
(CURDATE(), 'Calle A', 1), (CURDATE(), 'Calle A', 1), (CURDATE(), 'Calle A', 1),
(CURDATE(), 'Calle B', 2);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 1, 5, 100.00),            -- 500
(2, 1, 4, 100.00),            -- 400
(3, 2, 6,  50.00),            -- 300  -> Juan 1200
(4, 1, 1, 100.00);            -- Ana 100

SELECT calcular_fidelidad_cliente(1) AS juan_61_50,
       calcular_fidelidad_cliente(2) AS ana_5_50,
       calcular_fidelidad_cliente(3) AS luis_0;
-- Con la versión original (bug del nombre del parámetro) los tres darían
-- 4*0.5 + 1300*0.05 = 67.00.
