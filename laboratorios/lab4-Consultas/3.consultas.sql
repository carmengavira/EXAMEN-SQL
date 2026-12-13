-- =====================================================================
-- LAB 4 - DQL: consultas resueltas
-- Ejecutar DESPUÉS de 1.creacionTablas.sql y 2.popularBd.sql
--
-- Correcciones respecto a las soluciones del README original:
--  * Nombres de tabla escritos siempre igual que en el CREATE (Pedidos,
--    LineasPedido...). En Windows da igual, pero en Linux/Mac MariaDB
--    distingue mayúsculas y 'pedidos' o 'lineaspedido' dan error 1146.
--  * GROUP BY por el id (no por el nombre): dos usuarios pueden llamarse igual.
--  * "más de 3 meses" es > 3, no >= 3.
--  * Ganancias mensuales agrupadas por año Y mes (si no, se mezclan años).
--  * "Mayoría de productos no permitidos": si el cliente no tiene ningún
--    producto permitido, SUM devuelve NULL y la comparación fallaba.
-- =====================================================================


-- =====================================================================
-- 1. CONSULTAS BÁSICAS DE SELECCIÓN
-- =====================================================================

-- 1.1 Usuarios: solo nombre y email
SELECT nombre, email
FROM Usuarios;

-- 1.2 Empleados con su salario y su nombre (el nombre está en Usuarios)
SELECT u.nombre, e.salario
FROM Empleados e
JOIN Usuarios u ON e.usuarioId = u.id;

-- 1.3 Productos con precio >= 20
SELECT nombre, precio
FROM Productos
WHERE precio >= 20.00;

-- 1.4 Clientes con dirección, código postal y fecha de nacimiento
SELECT u.nombre, c.direccionEnvio, c.codigoPostal, c.fechaNacimiento
FROM Clientes c
JOIN Usuarios u ON c.usuarioId = u.id;


-- =====================================================================
-- 2. CONDICIONES Y FUNCIONES AGREGADAS
-- =====================================================================

-- 2.1 Salario medio de los empleados
SELECT AVG(salario) AS salario_promedio
FROM Empleados;

-- 2.2 Número de productos por tipo
-- (LEFT JOIN desde TiposProducto para que salgan también los tipos con 0)
SELECT tp.nombre AS tipo, COUNT(p.id) AS total_productos
FROM TiposProducto tp
LEFT JOIN Productos p ON p.tipoProductoId = tp.id
GROUP BY tp.id, tp.nombre;

-- 2.3 Pedidos de cada cliente con su nombre y fecha de realización
SELECT u.nombre AS cliente, p.id AS pedido, p.fechaRealizacion
FROM Pedidos p
JOIN Clientes c ON p.clienteId = c.id
JOIN Usuarios u ON c.usuarioId = u.id
ORDER BY u.nombre, p.fechaRealizacion;

-- 2.4 Cliente que ha pedido la menor variedad de productos
-- (COUNT(DISTINCT ...) para no contar dos veces el mismo producto)
SELECT u.nombre AS cliente, COUNT(DISTINCT lp.productoId) AS productos_distintos
FROM Clientes c
JOIN Usuarios u ON c.usuarioId = u.id
JOIN Pedidos p ON p.clienteId = c.id
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY c.id, u.nombre
ORDER BY productos_distintos ASC
LIMIT 1;


-- =====================================================================
-- 3. JOIN Y FILTRADO AVANZADO
-- =====================================================================

-- 3.1 Pedidos hechos por clientes que tenían 18 años o más EN LA FECHA DEL PEDIDO
SELECT u.nombre AS cliente, p.id AS pedido, p.fechaRealizacion
FROM Pedidos p
JOIN Clientes c ON p.clienteId = c.id
JOIN Usuarios u ON c.usuarioId = u.id
WHERE TIMESTAMPDIFF(YEAR, c.fechaNacimiento, p.fechaRealizacion) >= 18;

-- 3.2 Productos que no ha pedido ningún cliente menor de 18 años (edad actual)
SELECT pr.id AS producto_id, pr.nombre
FROM Productos pr
WHERE pr.id NOT IN (
    SELECT lp.productoId
    FROM LineasPedido lp
    JOIN Pedidos p ON lp.pedidoId = p.id
    JOIN Clientes c ON p.clienteId = c.id
    WHERE TIMESTAMPDIFF(YEAR, c.fechaNacimiento, CURDATE()) < 18
);
-- OJO: el cliente 2 nació el 2008-07-15, así que desde julio de 2026 ya es
-- mayor de edad y esta consulta devuelve TODOS los productos. Para la
-- edad en el momento de la compra, cambia CURDATE() por p.fechaRealizacion.

-- 3.3 Pedidos con sus líneas: nombre del producto y unidades
SELECT p.id AS pedido_id, pr.nombre AS producto, lp.unidades
FROM LineasPedido lp
JOIN Pedidos p ON lp.pedidoId = p.id
JOIN Productos pr ON lp.productoId = pr.id
ORDER BY p.id;

-- 3.4 Productos no permitidos para menores y su precio
SELECT nombre, precio
FROM Productos
WHERE puedeVenderseAMenores = FALSE;

-- 3.5 Clientes cuya mayoría de unidades pedidas son de productos NO permitidos a menores
-- Una sola pasada con SUM(CASE ...) en lugar de dos subconsultas. Así un
-- cliente sin productos permitidos cuenta 0 (y no NULL) en ese lado.
SELECT c.id AS cliente_id, u.nombre, u.email,
       SUM(CASE WHEN pr.puedeVenderseAMenores = FALSE THEN lp.unidades ELSE 0 END) AS uds_no_permitidas,
       SUM(CASE WHEN pr.puedeVenderseAMenores = TRUE  THEN lp.unidades ELSE 0 END) AS uds_permitidas
FROM Clientes c
JOIN Usuarios u ON c.usuarioId = u.id
JOIN Pedidos p ON p.clienteId = c.id
JOIN LineasPedido lp ON lp.pedidoId = p.id
JOIN Productos pr ON lp.productoId = pr.id
GROUP BY c.id, u.nombre, u.email
HAVING uds_no_permitidas > uds_permitidas;
-- Con los datos de 2.popularBd.sql nadie compra productos no permitidos,
-- así que devuelve 0 filas (es correcto).


-- =====================================================================
-- 4. SUBCONSULTAS Y CÁLCULOS
-- =====================================================================

-- 4.1 Cliente con más pedidos
SELECT u.nombre AS cliente, COUNT(p.id) AS total_pedidos
FROM Pedidos p
JOIN Clientes c ON p.clienteId = c.id
JOIN Usuarios u ON c.usuarioId = u.id
GROUP BY c.id, u.nombre
ORDER BY total_pedidos DESC
LIMIT 1;
-- (Si pudiera haber empate, usar HAVING COUNT(p.id) = (SELECT MAX(...)) como en 4.3)

-- 4.2 Importe total de cada pedido (SUM de precio * unidades)
SELECT p.id AS pedido_id, SUM(lp.precio * lp.unidades) AS total_precio
FROM Pedidos p
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY p.id;

-- 4.3 Pedido(s) con el importe máximo (si hay empate, salen todos)
SELECT p.id AS pedido_id, SUM(lp.precio * lp.unidades) AS total_precio
FROM Pedidos p
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY p.id
HAVING total_precio = (
    SELECT MAX(t.total)
    FROM (SELECT SUM(lp2.precio * lp2.unidades) AS total
          FROM LineasPedido lp2
          GROUP BY lp2.pedidoId) AS t       -- subconsulta en FROM: alias obligatorio
);

-- 4.4 Productos que no se han vendido nunca
SELECT pr.nombre
FROM Productos pr
LEFT JOIN LineasPedido lp ON lp.productoId = pr.id
WHERE lp.id IS NULL;

-- 4.5 Ganancias mensuales
SELECT YEAR(p.fechaRealizacion) AS anio, MONTH(p.fechaRealizacion) AS mes,
       SUM(lp.precio * lp.unidades) AS total_precio
FROM Pedidos p
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY YEAR(p.fechaRealizacion), MONTH(p.fechaRealizacion)
ORDER BY anio, mes;

-- 4.6 Empleado que ha gestionado más dinero en ventas
SELECT u.nombre AS empleado, SUM(lp.precio * lp.unidades) AS dinero
FROM Empleados e
JOIN Usuarios u ON e.usuarioId = u.id
JOIN Pedidos p ON p.empleadoId = e.id
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY e.id, u.nombre
ORDER BY dinero DESC
LIMIT 1;

-- 4.7 Empleados que han gestionado más de 1000 € en ventas
SELECT u.nombre AS empleado, SUM(lp.precio * lp.unidades) AS dinero
FROM Empleados e
JOIN Usuarios u ON e.usuarioId = u.id
JOIN Pedidos p ON p.empleadoId = e.id
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY e.id, u.nombre
HAVING dinero > 1000.00;

-- 4.8 Los 5 pedidos de mayor importe entre los que están por debajo de la media
SELECT p.id AS pedidoId, SUM(lp.unidades * lp.precio) AS importeTotal
FROM Pedidos p
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY p.id
HAVING importeTotal < (
    SELECT AVG(t.total)
    FROM (SELECT SUM(lp2.unidades * lp2.precio) AS total
          FROM LineasPedido lp2
          GROUP BY lp2.pedidoId) AS t
)
ORDER BY importeTotal DESC
LIMIT 5;

-- 4.9 Vista con el importe de cada pedido y el empleado encargado
-- Se toma empleadoId directamente de Pedidos, sin JOIN a Empleados: así los
-- pedidos sin empleado asignado (NULL) también aparecen en la vista (el
-- original hacía JOIN con Empleados y esos pedidos desaparecían).
CREATE OR REPLACE VIEW v_importes_pedidos AS
SELECT p.id AS pedidoId, p.empleadoId, SUM(lp.unidades * lp.precio) AS total_importe
FROM Pedidos p
JOIN LineasPedido lp ON lp.pedidoId = p.id
GROUP BY p.id, p.empleadoId;

-- Ejemplo de uso de la vista: total gestionado por cada empleado
SELECT empleadoId, SUM(total_importe) AS total
FROM v_importes_pedidos
WHERE empleadoId IS NOT NULL
GROUP BY empleadoId;

-- 4.10 Clientes que han pedido, en MÁS de 3 meses distintos del último año,
--      alguno de los 3 productos más vendidos (en unidades) de los últimos 5 años
SELECT u.nombre, c.fechaNacimiento, u.email
FROM Clientes c
JOIN Usuarios u ON c.usuarioId = u.id
JOIN Pedidos p ON p.clienteId = c.id
JOIN LineasPedido lp ON lp.pedidoId = p.id
JOIN (
    SELECT lp2.productoId
    FROM LineasPedido lp2
    JOIN Pedidos p2 ON lp2.pedidoId = p2.id
    WHERE p2.fechaRealizacion >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR)
    GROUP BY lp2.productoId
    ORDER BY SUM(lp2.unidades) DESC
    LIMIT 3
) AS top ON lp.productoId = top.productoId
WHERE p.fechaRealizacion >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
GROUP BY c.id, u.nombre, c.fechaNacimiento, u.email
HAVING COUNT(DISTINCT DATE_FORMAT(p.fechaRealizacion, '%Y-%m')) > 3;
-- "Último año" = los últimos 12 meses desde hoy. Como los datos de prueba
-- son de 2024, hoy devuelve 0 filas. Para comprobarla con esos datos,
-- cambia CURDATE() por '2024-12-31' en las dos fechas: sale 'Cliente Uno'.
