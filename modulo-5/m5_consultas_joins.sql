-- Motor utilizado: MySQL 8.0
USE Ventas_Tech_DB;

-- Datos adicionales pedidos en la consigna para probar los LEFT JOIN (correr una sola vez)
INSERT INTO clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
    (6, 'Julián Ortiz', 'julian@mail.com', 'Salta',   '2024-03-20'),
    (7, 'Sofía Paz',    'sofia@mail.com',  'Neuquén', '2024-03-22');

INSERT INTO productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
    (7, 'Webcam HD', 2, 65.00, 25, 1);

-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: juntar las ventas con cliente, ciudad, producto y categoría para usar después en Power BI.
SELECT 
    v.id_venta,
    v.fecha_venta AS fecha,
    c.nombre AS cliente,
    c.ciudad,
    p.nombre_producto AS producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta
FROM ventas v
INNER JOIN clientes c ON v.id_cliente = c.id_cliente
INNER JOIN productos p ON v.id_producto = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta;
-- Hallazgo: las 10 ventas están concentradas en marzo y Computación lidera lejos en facturación gracias a las laptops y monitores vendidos en Buenos Aires y Tucumán.

-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que todavía no compraron nada para pasárselos al equipo de CRM.
SELECT 
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 2 de los 7 clientes registrados (Julián Ortiz y Sofía Paz) nunca compraron; ambos se dieron de alta hace pocos días así que CRM debería mandarles un cupón de bienvenida.

-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: ver qué artículos del catálogo no tuvieron salidas para que el área de producto revise precio o stock.
SELECT 
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto;
-- Hallazgo: apareció 1 solo producto sin ventas (Webcam HD, de Accesorios, a $65); conviene que producto evalúe si falta promoción o si el precio quedó alto frente a otros periféricos.

-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: simular la comparación de facturación entre ventas de la primera quincena (Online) y segunda quincena (Presencial).
SELECT 
    canal, 
    SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Online' AS canal
    FROM ventas
    WHERE fecha_venta <= '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Presencial' AS canal
    FROM ventas
    WHERE fecha_venta > '2024-03-10'
) AS consolidado
GROUP BY canal;
-- Hallazgo: el canal Online facturó $3.620 frente a $2.564 del canal Presencial, impulsado principalmente por la compra grande de laptops al inicio del mes.
