-- =====================================================================
-- LAB 5 - Ejercicio 1: procedimiento registrar_cliente_premium
-- Ejecutar DESPUÉS de 1.creacionTablas.sql
--
-- Correcciones respecto a la solución del README:
--  * "Mes anterior" con MONTH(CURDATE()) - 1 falla en enero (da mes 0 y no
--    cambia de año). Se usan rangos de fechas: desde el día 1 del mes
--    anterior hasta el día 1 del mes actual.
--  * El EXIT HANDLER hacía ROLLBACK y lanzaba siempre 'Error al registrar
--    cliente premium', tapando el mensaje 'Límite de clientes premium
--    alcanzado' que pide el enunciado. Ahora hace ROLLBACK y RESIGNAL, que
--    vuelve a lanzar el error original con su mensaje.
-- =====================================================================

DELIMITER //

CREATE OR REPLACE PROCEDURE registrar_cliente_premium(
    IN p_email           VARCHAR(255),
    IN p_contrasena      VARCHAR(255),
    IN p_nombre          VARCHAR(255),
    IN p_direccionEnvio  VARCHAR(255),
    IN p_codigoPostal    VARCHAR(10),
    IN p_fechaNacimiento DATE
)
BEGIN
    -- Las DECLARE van siempre al principio del BEGIN, y el HANDLER después
    -- de las variables.
    DECLARE v_usuarioId        INT;
    DECLARE v_clienteId        INT;
    DECLARE v_pedidoId         INT;
    DECLARE v_smartphoneId     INT;
    DECLARE v_facturacion      DECIMAL(10, 2);
    DECLARE v_premiumPermitidos  INT;
    DECLARE v_premiumRegistrados INT;
    DECLARE v_inicioMesActual   DATE;
    DECLARE v_inicioMesAnterior DATE;

    -- Si algo falla: deshacer todo y relanzar el MISMO error
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Primer día del mes actual y del mes anterior (ej.: hoy 13/12/2026 ->
    -- 2026-12-01 y 2026-11-01; en enero el anterior es diciembre del año pasado)
    SET v_inicioMesActual   = DATE_FORMAT(CURDATE(), '%Y-%m-01');
    SET v_inicioMesAnterior = v_inicioMesActual - INTERVAL 1 MONTH;

    START TRANSACTION;

    -- 1. Facturación total del mes anterior
    SELECT COALESCE(SUM(lp.precio * lp.unidades), 0) INTO v_facturacion
    FROM LineasPedido lp
    JOIN Pedidos p ON lp.pedidoId = p.id
    WHERE p.fechaRealizacion >= v_inicioMesAnterior
      AND p.fechaRealizacion <  v_inicioMesActual;

    -- Un premium por cada 5000 € completos (12000 € -> 2)
    SET v_premiumPermitidos = FLOOR(v_facturacion / 5000);

    -- 2. Premium ya registrados este mes: clientes con un pedido de este mes
    --    que incluye un 'Smartphone' a precio 0
    SELECT COUNT(DISTINCT p.clienteId) INTO v_premiumRegistrados
    FROM Pedidos p
    JOIN LineasPedido lp ON lp.pedidoId = p.id
    JOIN Productos pr ON lp.productoId = pr.id
    WHERE pr.nombre = 'Smartphone'
      AND lp.precio = 0
      AND p.fechaRealizacion >= v_inicioMesActual;

    -- 3. ¿Se superaría el límite con este nuevo cliente?
    IF v_premiumRegistrados + 1 > v_premiumPermitidos THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Límite de clientes premium alcanzado';
    END IF;

    -- 4. Registrar como cliente normal: primero Usuarios, luego Clientes
    INSERT INTO Usuarios (email, contraseña, nombre)
    VALUES (p_email, p_contrasena, p_nombre);
    SET v_usuarioId = LAST_INSERT_ID();

    INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento)
    VALUES (v_usuarioId, p_direccionEnvio, p_codigoPostal, p_fechaNacimiento);
    SET v_clienteId = LAST_INSERT_ID();

    -- Producto 'Smartphone' (LIMIT 1 por si hubiera dos con el mismo nombre)
    SELECT id INTO v_smartphoneId
    FROM Productos
    WHERE nombre = 'Smartphone'
    LIMIT 1;

    IF v_smartphoneId IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'El producto Smartphone no existe';
    END IF;

    -- Pedido por defecto con una única línea: Smartphone a precio 0
    INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, clienteId)
    VALUES (CURDATE(), p_direccionEnvio, v_clienteId);
    SET v_pedidoId = LAST_INSERT_ID();

    INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio)
    VALUES (v_pedidoId, v_smartphoneId, 1, 0);

    COMMIT;
END //

DELIMITER ;


-- =====================================================================
-- PRUEBAS (vacían las tablas). Los CALL que deben fallar, ejecútalos
-- uno a uno en HeidiSQL.
-- =====================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE LineasPedido; TRUNCATE TABLE Pedidos; TRUNCATE TABLE Productos;
TRUNCATE TABLE TiposProducto; TRUNCATE TABLE Clientes; TRUNCATE TABLE Empleados;
TRUNCATE TABLE Usuarios;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Usuarios (email, contraseña, nombre) VALUES
('cliente1@example.com', 'password123', 'Cliente Uno'),
('cliente2@example.com', 'password123', 'Cliente Dos'),
('cliente3@example.com', 'password123', 'Cliente Tres');

INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(1, 'Calle A, 123', '41001', '1990-05-10'),
(2, 'Calle B, 456', '41002', '1985-08-20'),
(3, 'Calle C, 789', '41003', '2000-12-15');

-- CORREGIDO: el README insertaba productos con tipoProductoId 1 y 2 sin
-- crear antes los tipos -> fallaba la clave ajena.
INSERT INTO TiposProducto (nombre) VALUES ('Físicos'), ('Digitales');

INSERT INTO Productos (nombre, descripción, precio, tipoProductoId, puedeVenderseAMenores) VALUES
('Smartphone',  'Un teléfono inteligente', 800.00, 1, FALSE),
('Auriculares', 'Auriculares Bluetooth',   150.00, 1, TRUE),
('Cargador',    'Cargador rápido USB-C',    50.00, 1, TRUE);

-- Pedidos del mes anterior: 3200 € en total
INSERT INTO Pedidos (fechaRealizacion, fechaEnvio, direccionEntrega, clienteId) VALUES
(CURDATE() - INTERVAL 1 MONTH, NULL, 'Calle A, 123', 1),   -- pedido 1
(CURDATE() - INTERVAL 1 MONTH, NULL, 'Calle A, 123', 1),   -- pedido 2
(CURDATE() - INTERVAL 1 MONTH, NULL, 'Calle B, 456', 2);   -- pedido 3

INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(1, 1, 2, 800.00),   -- 1600
(1, 3, 1,  50.00),   --   50
(2, 2, 3, 150.00),   --  450
(3, 1, 1, 800.00),   --  800
(3, 2, 2, 150.00);   --  300  -> total 3200 €

-- Caso 1 (DEBE FALLAR): 3200 € -> 0 premium permitidos
-- Error esperado: 'Límite de clientes premium alcanzado'
CALL registrar_cliente_premium('premium1@example.com', 'password123',
     'Cliente Premium Uno', 'Calle Premium, 1', '41004', '1988-07-25');

-- Subimos la facturación del mes anterior a 6400 € -> 1 premium permitido
INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, clienteId) VALUES
(CURDATE() - INTERVAL 1 MONTH, 'Calle A, 123', 1);         -- pedido 4
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(4, 1, 4, 800.00);                                         -- +3200

-- Caso 2 (DEBE FUNCIONAR): se crea usuario, cliente y pedido con Smartphone a 0 €
CALL registrar_cliente_premium('premium1@example.com', 'password123',
     'Cliente Premium Uno', 'Calle Premium, 1', '41004', '1988-07-25');

SELECT u.nombre, p.id AS pedido, p.fechaRealizacion, lp.precio
FROM Usuarios u
JOIN Clientes c ON c.usuarioId = u.id
JOIN Pedidos p ON p.clienteId = c.id
JOIN LineasPedido lp ON lp.pedidoId = p.id
WHERE u.email = 'premium1@example.com';

-- Caso 3 (DEBE FALLAR): ya hay 1 premium este mes y solo se permite 1
CALL registrar_cliente_premium('premium2@example.com', 'password123',
     'Cliente Premium Dos', 'Calle Premium, 2', '41005', '1992-02-02');

-- Comprobación del ROLLBACK: premium2 no debe existir
SELECT COUNT(*) AS existe_premium2 FROM Usuarios WHERE email = 'premium2@example.com';
