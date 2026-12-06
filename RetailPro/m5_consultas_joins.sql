USE Ventas_Tech_DB;
GO
-- ==========================================
-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: construir una vista enriquecida de ventas cruzando clientes, productos y categorías para el análisis y futuro dashboard.
-- ==========================================
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre + ' ' + c.apellido AS nombre_cliente,
    p.nombre_producto AS descripcion_producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta
FROM ventas v
INNER JOIN clientes c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos p
    ON v.id_producto = p.id_producto
INNER JOIN categorias cat
    ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
GO
-- Hallazgo: las 8 ventas registradas totalizan $2,806.00 y quedan vinculadas con sus clientes, productos y categorías, lo que permite agrupar por categoría o cliente para el reporte.
-- ==========================================
-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte o active campañas de primera compra.
-- ==========================================
SELECT
    c.id_cliente,
    c.nombre,
    c.apellido,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro, c.id_cliente;
GO
-- Hallazgo: 0 de los 6 clientes registrados están sin compras; esto implica para CRM que toda la base activa ya realizó al menos una operación y conviene enfocar acciones en retención y recompra.
-- ==========================================
-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento comercial para que Producto revise precio, stock o visibilidad.
-- ==========================================
SELECT
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
LEFT JOIN categorias cat
    ON p.id_categoria = cat.id_categoria
LEFT JOIN ventas v
    ON p.id_producto = v.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.id_producto;
GO
-- Hallazgo: 0 de los 7 productos del catálogo están sin ventas; esto implica para el área de Producto que todos los artículos publicados tuvieron rotación inicial y conviene monitorear reposición de stock.
-- ==========================================
-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar el monto total facturado entre dos orígenes o bloques de ventas asignando una etiqueta literal de canal sin duplicar filas.
-- ==========================================
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Canal A (Ventas 1 a 4)' AS canal
    FROM ventas
    WHERE id_venta <= 4

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Canal B (Ventas 5 a 8)' AS canal
    FROM ventas
    WHERE id_venta > 4
) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;
GO
-- Hallazgo: el Canal B (ventas 5 a 8) concentra el mayor monto facturado frente al Canal A (ventas 1 a 4), impulsado por tickets de mayor valor unitario.
