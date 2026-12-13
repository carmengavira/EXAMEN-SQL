-- =====================================================================
-- Vacía todas las tablas de tiendaOnline (y reinicia los AUTO_INCREMENT).
-- TRUNCATE no funciona sobre tablas referenciadas por una FK, así que se
-- desactiva la comprobación de claves ajenas mientras tanto.
-- CORREGIDO: en el README original la última línea volvía a poner
-- FOREIGN_KEY_CHECKS=0; hay que dejarlo en 1 para que las FK sigan activas.
-- =====================================================================
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE LineasPedido;
TRUNCATE TABLE Pedidos;
TRUNCATE TABLE Productos;
TRUNCATE TABLE TiposProducto;
TRUNCATE TABLE Clientes;
TRUNCATE TABLE Empleados;
TRUNCATE TABLE Usuarios;
SET FOREIGN_KEY_CHECKS = 1;
