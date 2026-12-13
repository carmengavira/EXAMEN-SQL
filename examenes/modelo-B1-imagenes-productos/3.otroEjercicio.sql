-- =====================================================================
-- EJERCICIO EXTRA (otroejercicio.md)
-- Nombre del producto y fecha de la última foto subida, solo para los
-- productos cuyo tipo sea 'Digitales'.
-- Ejecutar después de 2.solucion.sql y 1.insertsFotos.sql
-- =====================================================================

-- * MAX(fecha) = la más reciente.
-- * JOIN normal con Imagenes: un producto sin fotos no tiene "última foto",
--   así que no sale (el Documental). Si quisieras que saliera con NULL,
--   cambia ese JOIN por LEFT JOIN.
-- * El filtro por tipo va en WHERE (es sobre filas, no sobre un agregado).
SELECT p.nombre AS producto, MAX(i.fechaSubida) AS ultima_subida
FROM Productos p
JOIN TiposProducto tp ON p.tipoProductoId = tp.id
JOIN Imagenes i ON i.productoId = p.id
WHERE tp.nombre = 'Digitales'
GROUP BY p.id, p.nombre
ORDER BY ultima_subida DESC;

-- Resultado esperado con 1.insertsFotos.sql:
--   Libro Electrónico 2024-06-30, Curso Online 2024-03-15,
--   Videojuego 2024-02-05, Película NULL (su única foto no tiene fecha;
--   MAX ignora los NULL y, si todos lo son, devuelve NULL)
