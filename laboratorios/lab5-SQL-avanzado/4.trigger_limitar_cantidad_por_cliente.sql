-- =====================================================================
-- LAB 5 - Ejercicio 2: trigger limitar_cantidad_por_cliente
-- Ejecutar DESPUÉS de 1.creacionTablas.sql
--
-- Correcciones respecto a la solución del README:
--  * ERROR GORDO: la variable local se llamaba clienteId, igual que la
--    columna. Dentro de un trigger/procedimiento la VARIABLE tiene
--    prioridad, así que "WHERE clienteId = clienteId" es siempre cierto y
--    contaba los pedidos de TODOS los clientes. Regla: nombra las variables
--    con prefijo (v_..., p_...) para que nunca coincidan con una columna.
--  * El enunciado dice "10 o más pedidos" -> >= 10 (no > 10).
--  * La media hacía COUNT(p.id) tras un LEFT JOIN con las líneas, que cuenta
--    LÍNEAS y no pedidos. Se usa COUNT(DISTINCT p.id).
--  * Se quita el bloque de depuración (limiteUnidades = 0).
--
-- Decisión: el historial del cliente son sus pedidos ANTERIORES, sin contar
-- el pedido al que se está añadiendo la línea (que aún está a medias).
-- =====================================================================

DELIMITER //

CREATE OR REPLACE TRIGGER limitar_cantidad_por_cliente
BEFORE INSERT ON LineasPedido
FOR EACH ROW
BEGIN
    DECLARE v_clienteId      INT DEFAULT NULL;
    DECLARE v_numPedidos     INT DEFAULT 0;
    DECLARE v_mediaUnidades  DECIMAL(10, 2) DEFAULT 0;
    DECLARE v_limite         INT DEFAULT 200;
    DECLARE v_totalPedido    INT DEFAULT 0;
    DECLARE v_mensaje        VARCHAR(255);

    -- Cliente del pedido al que se añade la línea
    SELECT clienteId INTO v_clienteId
    FROM Pedidos
    WHERE id = NEW.pedidoId;

    -- Número de pedidos anteriores del cliente
    SELECT COUNT(*) INTO v_numPedidos
    FROM Pedidos
    WHERE clienteId = v_clienteId
      AND id <> NEW.pedidoId;

    IF v_numPedidos >= 10 THEN
        -- Media de unidades por pedido = unidades totales / nº de pedidos
        SELECT COALESCE(SUM(lp.unidades), 0) / COUNT(DISTINCT p.id)
          INTO v_mediaUnidades
        FROM Pedidos p
        LEFT JOIN LineasPedido lp ON lp.pedidoId = p.id
        WHERE p.clienteId = v_clienteId
          AND p.id <> NEW.pedidoId;

        SET v_limite = FLOOR(v_mediaUnidades * 2);
    END IF;
    -- (si tiene menos de 10 pedidos se queda el valor por defecto: 200)

    -- Unidades que ya tiene el pedido + las de la nueva línea
    SELECT COALESCE(SUM(unidades), 0) INTO v_totalPedido
    FROM LineasPedido
    WHERE pedidoId = NEW.pedidoId;

    SET v_totalPedido = v_totalPedido + NEW.unidades;

    IF v_totalPedido > v_limite THEN
        SET v_mensaje = CONCAT('El pedido excede el límite de ', v_limite,
                               ' unidades permitidas para este cliente.');
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = v_mensaje;
    END IF;
END //

DELIMITER ;


-- =====================================================================
-- PRUEBAS (vacían las tablas). Las que deben fallar, una a una.
-- =====================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE LineasPedido; TRUNCATE TABLE Pedidos; TRUNCATE TABLE Productos;
TRUNCATE TABLE TiposProducto; TRUNCATE TABLE Clientes; TRUNCATE TABLE Empleados;
TRUNCATE TABLE Usuarios;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Usuarios (email, contraseña, nombre) VALUES
('cliente1@example.com', 'password123', 'Cliente Uno'),   -- 10 pedidos previos
('cliente2@example.com', 'password123', 'Cliente Dos');   -- 1 pedido previo

INSERT INTO Clientes (usuarioId, direccionEnvio, codigoPostal, fechaNacimiento) VALUES
(1, 'Calle A, 123', '41001', '1990-05-10'),
(2, 'Calle B, 456', '41002', '1985-08-20');

INSERT INTO TiposProducto (nombre) VALUES ('Electrónica');

INSERT INTO Productos (nombre, descripción, precio, tipoProductoId, puedeVenderseAMenores) VALUES
('Producto A', 'Descripción A', 100.00, 1, TRUE),
('Producto B', 'Descripción B', 200.00, 1, TRUE),
('Producto C', 'Descripción C',  50.00, 1, TRUE);

-- Cliente 1: pedidos 1..10, uno por línea, con 50+30+40+50+60+70+80+90+100+100 = 670 uds
INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, clienteId) VALUES
(CURDATE(), 'Calle A, 123', 1), (CURDATE(), 'Calle A, 123', 1),
(CURDATE(), 'Calle A, 123', 1), (CURDATE(), 'Calle A, 123', 1),
(CURDATE(), 'Calle A, 123', 1), (CURDATE(), 'Calle A, 123', 1),
(CURDATE(), 'Calle A, 123', 1), (CURDATE(), 'Calle A, 123', 1),
(CURDATE(), 'Calle A, 123', 1), (CURDATE(), 'Calle A, 123', 1);

-- (cada INSERT por separado: el trigger salta por cada fila y así se ve mejor)
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (1, 1, 50, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (2, 1, 30, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (3, 1, 40, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (4, 1, 50, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (5, 1, 60, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (6, 1, 70, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (7, 1, 80, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (8, 1, 90, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (9, 1, 100, 100.00);
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (10, 1, 100, 100.00);

-- Pedido 11 del cliente 1 (vacío) y pedido 12 del cliente 2 con 50 uds
INSERT INTO Pedidos (fechaRealizacion, direccionEntrega, clienteId) VALUES
(CURDATE(), 'Calle A, 123', 1),   -- 11
(CURDATE(), 'Calle B, 456', 2);   -- 12
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (12, 1, 50, 100.00);

-- Cliente 1: 10 pedidos previos, media 670 / 10 = 67 -> límite 134
-- Caso 1 (DEBE FUNCIONAR): pedido 11 con 50 uds (50 <= 134)
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (11, 2, 50, 200.00);

-- Caso 2 (DEBE FALLAR): 50 + 100 = 150 > 134
-- Error esperado: 'El pedido excede el límite de 134 unidades permitidas para este cliente.'
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (11, 1, 100, 100.00);

-- Cliente 2: menos de 10 pedidos -> límite fijo 200
-- Caso 3 (DEBE FUNCIONAR): 50 + 100 = 150 <= 200
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (12, 2, 100, 200.00);

-- Caso 4 (DEBE FALLAR): 150 + 60 = 210 > 200
-- Error esperado: 'El pedido excede el límite de 200 unidades permitidas para este cliente.'
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES (12, 3, 60, 50.00);

SELECT pedidoId, SUM(unidades) AS unidades FROM LineasPedido
WHERE pedidoId IN (11, 12) GROUP BY pedidoId;   -- 11 -> 50, 12 -> 150
