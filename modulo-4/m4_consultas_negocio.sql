-- Motor utilizado: MySQL 8.0
USE Ventas_Tech_DB;

-- === CONSULTA 1: Resumen ejecutivo mensual ===

SELECT 
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(id_venta) AS cantidad_pedidos,
    ROUND(AVG(cantidad * precio_unitario), 2) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- === CONSULTA 2: Ranking de productos (Top 5) ===

SELECT 
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_generado
FROM ventas
GROUP BY id_producto
ORDER BY total_generado DESC
LIMIT 5;

-- === CONSULTA 3: Clientes recurrentes ===

SELECT 
    id_cliente,
    COUNT(id_venta) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;

-- === CONSULTA 4: Productos por encima/por debajo del promedio ===

WITH ventas_por_producto AS (
    SELECT 
        id_producto,
        SUM(cantidad * precio_unitario) AS total_producto
    FROM ventas
    GROUP BY id_producto
)
SELECT 
    id_producto,
    total_producto,
    CASE 
        WHEN total_producto > (SELECT AVG(total_producto) FROM ventas_por_producto) THEN 'Por encima'
        ELSE 'Por debajo'
    END AS rendimiento_vs_promedio
FROM ventas_por_producto
ORDER BY total_producto DESC;

-- === HALLAZGOS DE NEGOCIO ===

-- 1. En marzo se facturaron $6.184 en 10 pedidos, dejando un ticket promedio de $618,40 por compra.
-- 2. El producto 1 concentra más de la mitad de los ingresos ($3.600 de $6.184) con apenas 3 unidades vendidas, mientras que el producto 2 es el más demandado en cantidad (13 unidades) pero aporta solo $364.
-- 3. Los 5 clientes registrados compraron exactamente 2 veces cada uno (todos son recurrentes), pero el cliente 1 lidera el gasto total con $2.640 (el 42,7% de la facturación).
