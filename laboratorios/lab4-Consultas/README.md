# Lab 4: consultas (DQL)

Ejecuta `1.creacionTablas.sql`, `2.popularBd.sql` y después las consultas de `3.consultas.sql`.

**Enunciados** (numerados igual que en el script):

1. Básicas: usuarios (nombre y email) · empleados con salario y nombre · productos con precio de 20 € o más · clientes con dirección, CP y fecha de nacimiento.
2. Agregados: salario medio · número de productos por tipo · pedidos de cada cliente con su fecha · cliente con menor variedad de productos.
3. JOIN: pedidos de clientes mayores de edad · productos que no ha pedido ningún menor · pedidos con sus líneas (producto y unidades) · productos no permitidos a menores · clientes cuya mayoría de unidades son de productos no permitidos a menores.
4. Subconsultas: cliente con más pedidos · importe de cada pedido · pedido(s) de importe máximo · productos nunca vendidos · ganancias mensuales · empleado que más dinero ha gestionado · empleados con más de 1000 € · los 5 pedidos más caros por debajo de la media · vista de importes por pedido y empleado · clientes que en más de 3 meses distintos del último año pidieron uno de los 3 productos más vendidos de los últimos 5 años.

**Correcciones sobre las soluciones originales** (explicadas en el script):
- Las tablas se escriben con las mismas mayúsculas que en el `CREATE`. En Linux o Mac, `pedidos` en minúsculas da error.
- `GROUP BY` por id, no por nombre.
- "Más de 3 meses" es `> 3`, no `>= 3`.
- Las ganancias mensuales se agrupan por año y mes.
- La consulta de la "mayoría" fallaba con clientes sin productos permitidos (por el NULL).

**Ojo con las fechas:** los datos de prueba son de 2024. Las consultas que usan `CURDATE()` ("último año", edad actual) dan menos filas, o ninguna, según cuándo se ejecuten. En el script se explica cómo probarlas.
