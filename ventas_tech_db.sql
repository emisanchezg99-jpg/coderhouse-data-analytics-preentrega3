-- ==========================================
-- 1. DROP (eliminar objetos anteriores si existen)
-- ==========================================
IF DB_ID('Ventas_Tech_DB') IS NOT NULL
BEGIN
    USE Ventas_Tech_DB;
    IF OBJECT_ID('dbo.ventas', 'U') IS NOT NULL DROP TABLE dbo.ventas;
    IF OBJECT_ID('dbo.productos', 'U') IS NOT NULL DROP TABLE dbo.productos;
    IF OBJECT_ID('dbo.clientes', 'U') IS NOT NULL DROP TABLE dbo.clientes;
    IF OBJECT_ID('dbo.categorias', 'U') IS NOT NULL DROP TABLE dbo.categorias;
END
GO

USE master;
GO

IF DB_ID('Ventas_Tech_DB') IS NOT NULL
BEGIN
    ALTER DATABASE Ventas_Tech_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Ventas_Tech_DB;
END
GO

-- ==========================================
-- 2. CREATE (base de datos y 4 tablas)
-- ==========================================
CREATE DATABASE Ventas_Tech_DB;
GO

USE Ventas_Tech_DB;
GO

CREATE TABLE categorias (
    id_categoria INT IDENTITY(1,1) PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL UNIQUE
);
GO

CREATE TABLE clientes (
    id_cliente INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    fecha_registro DATE NOT NULL DEFAULT GETDATE()
);
GO

CREATE TABLE productos (
    id_producto INT IDENTITY(1,1) PRIMARY KEY,
    id_categoria INT NOT NULL,
    nombre_producto VARCHAR(150) NOT NULL,
    precio DECIMAL(10,2) NOT NULL CHECK (precio > 0),
    stock INT NOT NULL DEFAULT 0 CHECK (stock >= 0),
    activo BIT NOT NULL DEFAULT 1,
    CONSTRAINT FK_productos_categorias FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria)
);
GO

CREATE TABLE ventas (
    id_venta INT IDENTITY(1,1) PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL CHECK (cantidad > 0),
    precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario > 0),
    fecha_venta DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_ventas_clientes FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente),
    CONSTRAINT FK_ventas_productos FOREIGN KEY (id_producto)
        REFERENCES productos(id_producto)
);
GO

-- ==========================================
-- 3. INSERT (25 registros en total)
-- ==========================================
INSERT INTO categorias (nombre_categoria) VALUES
('Notebooks'),
('Periféricos'),
('Monitores'),
('Audio y Accesorios');
GO

INSERT INTO clientes (nombre, apellido, email) VALUES
('Lucía', 'Gómez', 'lucia.gomez@mail.com'),
('Martín', 'Pérez', 'martin.perez@mail.com'),
('Camila', 'Rodríguez', 'camila.rodriguez@mail.com'),
('Diego', 'Fernández', 'diego.fernandez@mail.com'),
('Sofía', 'López', 'sofia.lopez@mail.com'),
('Lucas', 'Martínez', 'lucas.martinez@mail.com');
GO

INSERT INTO productos (id_categoria, nombre_producto, precio, stock, activo) VALUES
(1, 'Notebook Lenovo IdeaPad 15"', 850.00, 12, 1),
(1, 'Notebook HP Pavilion 14"', 920.00, 8, 1),
(2, 'Teclado Mecánico Redragon', 65.00, 25, 1),
(2, 'Mouse Inalámbrico Logitech M170', 22.00, 40, 1),
(3, 'Monitor Samsung 24" IPS', 240.00, 10, 1),
(3, 'Monitor LG UltraWide 29"', 360.00, 5, 1),
(4, 'Auriculares Sony WH-CH520', 75.00, 18, 1);
GO

INSERT INTO ventas (id_cliente, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 1, 850.00),
(2, 3, 2, 65.00),
(3, 5, 1, 240.00),
(4, 4, 3, 22.00),
(5, 2, 1, 920.00),
(6, 7, 2, 75.00),
(1, 6, 1, 360.00),
(3, 3, 1, 65.00);
GO

-- ==========================================
-- 4. VALIDACIÓN
-- ==========================================
SELECT * FROM categorias;
SELECT * FROM clientes;
SELECT * FROM productos;
SELECT * FROM ventas;

SELECT
    (SELECT COUNT(*) FROM categorias) AS total_categorias,
    (SELECT COUNT(*) FROM clientes) AS total_clientes,
    (SELECT COUNT(*) FROM productos) AS total_productos,
    (SELECT COUNT(*) FROM ventas) AS total_ventas,
    (
        (SELECT COUNT(*) FROM categorias) +
        (SELECT COUNT(*) FROM clientes) +
        (SELECT COUNT(*) FROM productos) +
        (SELECT COUNT(*) FROM ventas)
    ) AS total_general_registros;
GO
