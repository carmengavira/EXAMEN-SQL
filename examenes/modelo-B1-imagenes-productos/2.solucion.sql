-- =====================================================================
-- EXAMEN DE LABORATORIO - Modelo B1 (Imágenes de productos)
-- Orden de ejecución:
--   0.creacionTablas.sql -> 0.poblarBd.sql -> 2.solucion.sql (ej. 1 y 3)
--   -> 1.insertsFotos.sql -> consultas de este fichero / 3.otroEjercicio.sql
-- (Si ejecutas este fichero entero de una vez, la tabla estará vacía al
--  hacer la consulta; vuelve a lanzarla después de 1.insertsFotos.sql.)
-- =====================================================================

DROP TABLE IF EXISTS Imagenes;

-- ---------------------------------------------------------------------
-- 1. CREACIÓN DE TABLA (3 puntos)
-- ---------------------------------------------------------------------
-- Cómo sale cada requisito del enunciado:
--  * "varias imágenes de cada producto"   -> relación 1:N, la FK va en Imagenes
--  * url máx. 255 caracteres, no nula      -> VARCHAR(255) NOT NULL
--  * cuál es la foto "principal"           -> BOOLEAN (por defecto FALSE)
--  * fecha de subida opcional              -> DATE que admite NULL
--  * si el producto cambia de id, se actualiza -> ON UPDATE CASCADE
--  * si el producto se borra, se borran sus imágenes -> ON DELETE CASCADE
CREATE TABLE Imagenes (
    id          INT PRIMARY KEY AUTO_INCREMENT,
    productoId  INT NOT NULL,
    url         VARCHAR(255) NOT NULL,
    esPrincipal BOOLEAN NOT NULL DEFAULT FALSE,
    fechaSubida DATE,                       -- opcional (NULL permitido)
    FOREIGN KEY (productoId) REFERENCES Productos(id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);
-- Nota: la versión que tenías ponía "fechaSubida DATE DEFAULT CURDATE()".
-- También es válida en MariaDB (>= 10.2): si no se indica la fecha se
-- guarda la de hoy, y NULL se sigue pudiendo poner a mano.


-- ---------------------------------------------------------------------
-- 3. TRIGGER (4 puntos): un producto no puede tener más de 5 fotos
-- ---------------------------------------------------------------------
-- BEFORE INSERT: se cuentan las fotos que YA tiene el producto. Si ya
-- tiene 5, la nueva sería la 6ª -> error. Por eso la condición es >= 5.
DELIMITER //

CREATE OR REPLACE TRIGGER tg_maximo_fotos_producto
BEFORE INSERT ON Imagenes
FOR EACH ROW
BEGIN
    DECLARE v_totalFotos INT DEFAULT 0;

    SELECT COUNT(*) INTO v_totalFotos
    FROM Imagenes
    WHERE productoId = NEW.productoId;

    IF v_totalFotos >= 5 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Un producto no puede tener más de 5 fotos';
    END IF;
END //

DELIMITER ;
-- Para nota (no lo pide el enunciado): la regla también se podría saltar
-- con un UPDATE que cambie el productoId de una imagen; se cubriría con
-- otro trigger igual pero BEFORE UPDATE.


-- ---------------------------------------------------------------------
-- 2. CONSULTA (3 puntos)
-- Nombre del producto y nº de imágenes, solo los que tienen menos de 3
-- (0, 1 o 2), de menor a mayor.
-- ---------------------------------------------------------------------
-- * LEFT JOIN para que salgan los productos con 0 fotos.
-- * COUNT(i.id) y no COUNT(*): con LEFT JOIN, un producto sin fotos tiene
--   una fila con i.id = NULL; COUNT(*) contaría 1, COUNT(i.id) cuenta 0.
-- * El filtro va en HAVING porque es sobre un agregado.
SELECT p.nombre AS producto, COUNT(i.id) AS total_fotos
FROM Productos p
LEFT JOIN Imagenes i ON i.productoId = p.id
GROUP BY p.id, p.nombre
HAVING total_fotos < 3
ORDER BY total_fotos ASC, p.nombre;

-- Resultado esperado tras 1.insertsFotos.sql:
--   Camiseta 0, Documental 0, Película 1, Tableta Gráfica 1,
--   Curso Online 2, Videojuego 2


-- ---------------------------------------------------------------------
-- PRUEBAS DEL TRIGGER (después de 1.insertsFotos.sql)
-- ---------------------------------------------------------------------
-- Debe FALLAR: la Laptop (id 2) ya tiene 5 fotos
-- INSERT INTO Imagenes (productoId, url, esPrincipal, fechaSubida) VALUES
-- (2, '/img/laptop/06.jpg', FALSE, '2024-01-06');

-- Debe FUNCIONAR: el Libro Electrónico (id 3) tiene 4 y pasa a 5
-- INSERT INTO Imagenes (productoId, url, esPrincipal, fechaSubida) VALUES
-- (3, '/img/libro-electronico/muestra3.jpg', FALSE, '2024-07-01');

-- Prueba de las cascadas del ejercicio 1 (Videojuego, id 4, no tiene pedidos):
-- UPDATE Productos SET id = 44 WHERE id = 4;
-- SELECT * FROM Imagenes WHERE productoId = 44;   -- 2 filas
-- DELETE FROM Productos WHERE id = 44;
-- SELECT * FROM Imagenes WHERE productoId = 44;   -- 0 filas
