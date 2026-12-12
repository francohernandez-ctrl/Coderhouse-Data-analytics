USE Ventas_Tech_DB;
GO

-- ============================================================
-- DATOS DE PRUEBA ADICIONALES
-- Propósito:
-- Crear un cliente y un producto sin ventas para validar
-- correctamente las consultas LEFT JOIN.
-- ============================================================

-- Cliente sin compras

IF NOT EXISTS (
    SELECT 1
    FROM clientes
    WHERE id_cliente = 6
       OR email = 'juan.perez@mail.com'
       OR nombre = 'Juan Perez'
)
BEGIN
    INSERT INTO clientes (
        id_cliente,
        nombre,
        email,
        ciudad,
        fecha_registro
    )
    VALUES (
        6,
        'Juan Perez',
        'juan.perez@mail.com',
        'Salta',
        '2024-03-20'
    );

    PRINT 'Cliente de prueba insertado.';
END
ELSE
BEGIN
    PRINT 'Cliente de prueba ya existe.';
END;
GO

-- Producto sin ventas

IF EXISTS (
    SELECT 1
    FROM categorias
    WHERE id_categoria = 2
)
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM productos
        WHERE id_producto = 7
           OR nombre_producto = 'Webcam Full HD'
    )
    BEGIN
        INSERT INTO productos (
            id_producto,
            nombre_producto,
            id_categoria,
            precio,
            stock,
            activo
        )
        VALUES (
            7,
            'Webcam Full HD',
            2,
            75.00,
            20,
            1
        );

        PRINT 'Producto de prueba insertado.';
    END
    ELSE
    BEGIN
        PRINT 'Producto de prueba ya existe.';
    END

END
ELSE
BEGIN
    RAISERROR(
        'No existe la categoría 2. No se puede insertar el producto de prueba.',
        16,
        1
    );
END;
GO

-- ============================================================
-- CONSULTA 1: Vista base del proyecto (INNER JOIN)
-- Propósito:
-- Consolidar información de ventas, clientes, productos y
-- categorías para utilizarla como fuente de datos en Power BI.
-- ============================================================

SELECT
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria,
    v.cantidad,
    v.precio_unitario,
    (v.cantidad * v.precio_unitario) AS total_venta
FROM ventas v
INNER JOIN clientes c
    ON v.id_cliente = c.id_cliente
INNER JOIN productos p
    ON v.id_producto = p.id_producto
INNER JOIN categorias cat
    ON p.id_categoria = cat.id_categoria;

-- Hallazgo:
-- La consulta integra información comercial, geográfica y de
-- catálogo en una única vista lista para crear dashboards
-- y realizar segmentaciones en Power BI.


-- ============================================================
-- CONSULTA 2: Clientes sin ventas (LEFT JOIN)
-- Propósito:
-- Identificar clientes registrados que aún no realizaron compras
-- para futuras acciones de CRM.
-- ============================================================

SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes c
LEFT JOIN ventas v
    ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Hallazgo:
-- Se identifica 1 cliente sin compras registradas.
-- CRM puede contactarlo mediante campañas de bienvenida
-- o promociones para incentivar su primera compra.


-- ============================================================
-- CONSULTA 3: Productos sin ventas (LEFT JOIN)
-- Propósito:
-- Detectar productos del catálogo que aún no registran ventas.
-- ============================================================

SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos p
LEFT JOIN ventas v
    ON p.id_producto = v.id_producto
LEFT JOIN categorias cat
    ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;

-- Hallazgo:
-- Se detecta 1 producto sin ventas registradas.
-- El área de producto puede analizar acciones comerciales
-- para aumentar su visibilidad y rotación.


-- ============================================================
-- CONSULTA 4: Consolidado por canal (UNION ALL)
-- Propósito:
-- Comparar ventas entre dos segmentos definidos por ciudad.
-- La columna "canal" se genera dentro de cada SELECT.
-- ============================================================

SELECT
    canal,
    SUM(ISNULL(total, 0)) AS total_canal
FROM
(
    SELECT
        v.fecha_venta,
        (v.cantidad * v.precio_unitario) AS total,
        'Buenos Aires' AS canal
    FROM ventas v
    INNER JOIN clientes c
        ON v.id_cliente = c.id_cliente
    WHERE c.ciudad = 'Buenos Aires'

    UNION ALL

    SELECT
        v.fecha_venta,
        (v.cantidad * v.precio_unitario) AS total,
        'Interior' AS canal
    FROM ventas v
    INNER JOIN clientes c
        ON v.id_cliente = c.id_cliente
    WHERE c.ciudad <> 'Buenos Aires'

) AS consolidado
GROUP BY canal
ORDER BY total_canal DESC;

-- Hallazgo:
-- El consolidado permite comparar la facturación generada
-- por clientes de Buenos Aires frente al resto de las ciudades,
-- identificando el segmento con mayor aporte a los ingresos.
