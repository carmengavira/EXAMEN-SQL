-- =====================================================================
-- LAB 2 - Inserciones que DEBEN FALLAR
-- Ejecutar DESPUÉS de 2.popularBd.sql.
-- El pedido 3 es del cliente 2 (menor de edad). La segunda línea lleva el
-- Videojuego (puedeVenderseAMenores = FALSE), así que el trigger
-- check_edad_minorista lanza:
--   'El cliente debe tener al menos 18 años para comprar este producto.'
-- OJO: las dos filas van en el MISMO INSERT, así que si una falla no se
-- inserta ninguna (tampoco la del Curso Online, que sí estaba permitida).
-- =====================================================================

-- Insertar datos en la tabla Pedidos
INSERT INTO Pedidos (fechaRealizacion, fechaEnvio, direccionEntrega, comentarios, clienteId, empleadoId) VALUES
('2024-10-02', NULL, '456 Avenida Secundaria', 'Entregar en recepción', 2, NULL);

-- Insertar datos en la tabla LineasPedido - Conjunto de inserciones con error
-- Incluye un producto no permitido para menores (Videojuego) que causará un error para el cliente menor de 18 años
INSERT INTO LineasPedido (pedidoId, productoId, unidades, precio) VALUES
(3, 6, 1, 29.99),    -- Curso online (permitido)
(3, 4, 1, 59.99);    -- Videojuego (restringido para menores y fallará si cliente tiene menos de 18 años)
