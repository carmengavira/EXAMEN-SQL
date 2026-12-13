# Lab 5: SQL avanzado

Ejecuta `1.creacionTablas.sql` y `2.popularBd.sql`, y después cada ejercicio. Cada script crea su objeto y trae sus pruebas (vacía las tablas e inserta datos propios). `0.vaciarTablas.sql` vacía todas las tablas.

| Script | Enunciado |
|---|---|
| `3.procedimiento_registrar_cliente_premium.sql` | Registrar un cliente premium. Se permite uno por cada 5000 € facturados el mes anterior. Los premium del mes son los clientes con un pedido de este mes que lleva un Smartphone a 0 €. Si se supera el límite, error "Límite de clientes premium alcanzado". Si no, se crea Usuario + Cliente + un pedido con un Smartphone a 0 €, todo en una transacción. |
| `4.trigger_limitar_cantidad_por_cliente.sql` | Antes de insertar una línea de pedido: si el cliente tiene menos de 10 pedidos, el límite es de 200 uds por pedido; con 10 o más, el límite es el doble de su media de unidades por pedido. |
| `5.funcion_calcular_fidelidad_cliente.sql` | Índice = nº de pedidos × 0,5 + gasto total × 0,05; vale 0 si no hay pedidos. Devuelve DECIMAL(10,2). |
| `6.vista_pedidos_fidelidad.sql` | Vista `VistaPedidosFidelidad`: cliente, nombre, email, pedidos y facturación del mes anterior e índice de fidelidad. |

**Errores corregidos respecto a las soluciones del README original:**
- `2.popularBd.sql` acababa en `,` en vez de `;`, y el último INSERT fallaba.
- **Trigger y función:** la variable o el parámetro se llamaba `clienteId`, igual que la columna. Con `WHERE clienteId = clienteId` se compara la variable consigo misma, así que siempre es cierto y se contaban los pedidos de **todos** los clientes. Para evitarlo, usa prefijos `v_` y `p_` en variables y parámetros.
- **Trigger:** la condición era `> 10` en vez de `>= 10`, y la media contaba líneas en lugar de pedidos.
- **Procedimiento:** el handler tapaba el mensaje "Límite de clientes premium alcanzado". Ahora hace `ROLLBACK` + `RESIGNAL` y se conserva el mensaje.
- **Procedimiento y vista:** `MONTH(CURDATE()) - 1` falla en enero. Se usan rangos de fechas, probados también simulando el 10/01/2027.
- **Datos de prueba del procedimiento:** faltaban los `TiposProducto`.
- El bloque de `TRUNCATE` terminaba con `FOREIGN_KEY_CHECKS=0` en vez de `=1`.
