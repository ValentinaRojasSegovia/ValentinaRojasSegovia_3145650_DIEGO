
-- PASO 1: CREAR SCHEMA

CREATE SCHEMA IF NOT EXISTS tienda;

-- PASO 2: CREAR TABLAS

-- Tabla categorias
CREATE TABLE tienda.categorias (
    id_categoria SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    descripcion TEXT
);

-- Tabla proveedores
CREATE TABLE tienda.proveedores (
    id_proveedor SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    telefono TEXT,
    direccion TEXT,
    email TEXT
);

-- Tabla clientes
CREATE TABLE tienda.clientes (
    id_cliente SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    telefono TEXT,
    direccion TEXT,
    email TEXT
);

-- Tabla productos
CREATE TABLE tienda.productos (
    id_producto SERIAL PRIMARY KEY,
    nombre TEXT NOT NULL,
    precio NUMERIC(10,2) NOT NULL,
    stock INTEGER NOT NULL DEFAULT 0,
    id_categoria INTEGER NOT NULL,
    id_proveedor INTEGER NOT NULL,
    CONSTRAINT fk_categoria FOREIGN KEY (id_categoria) 
        REFERENCES tienda.categorias(id_categoria),
    CONSTRAINT fk_proveedor FOREIGN KEY (id_proveedor) 
        REFERENCES tienda.proveedores(id_proveedor)
);

-- Tabla ventas
CREATE TABLE tienda.ventas (
    id_venta SERIAL PRIMARY KEY,
    fecha TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_cliente INTEGER NOT NULL,
    total NUMERIC(10,2),
    CONSTRAINT fk_cliente FOREIGN KEY (id_cliente) 
        REFERENCES tienda.clientes(id_cliente) ON DELETE RESTRICT
);

-- Tabla detalle_ventas
CREATE TABLE tienda.detalle_ventas (
    id_detalle SERIAL PRIMARY KEY,
    id_venta INTEGER NOT NULL,
    id_producto INTEGER NOT NULL,
    cantidad INTEGER NOT NULL,
    precio_unitario NUMERIC(10,2) NOT NULL,
    subtotal NUMERIC(10,2) NOT NULL,
    CONSTRAINT fk_venta FOREIGN KEY (id_venta) 
        REFERENCES tienda.ventas(id_venta) ON DELETE CASCADE,
    CONSTRAINT fk_producto FOREIGN KEY (id_producto) 
        REFERENCES tienda.productos(id_producto)
);

-- PASO 3: INSERTAR DATOS INICIALES

-- Insertar categorías
INSERT INTO tienda.categorias (nombre, descripcion) VALUES
('Lácteos', 'Productos derivados de la leche'),
('Panadería', 'Productos de harina y pan'),
('Granos', 'Granos y cereales');

-- Insertar proveedores
INSERT INTO tienda.proveedores (nombre, telefono, direccion, email) VALUES
('Mayorista Central', '3001234567', 'Calle 10 #20-30', 'mayorista@email.com'),
('Distribuidora del Sur', '3109876543', 'Carrera 5 #15-20', 'distri@email.com'),
('Proveedora Local', '3205556677', 'Avenida 8 #12-15', 'local@email.com');

-- Insertar clientes
INSERT INTO tienda.clientes (nombre, telefono, direccion, email) VALUES
('Juan Pérez', '3151234567', 'Calle 20 #10-15', 'juan@email.com'),
('María García', '3167891234', 'Carrera 15 #8-20', 'maria@email.com'),
('Carlos López', '3185556789', 'Avenida 12 #5-10', 'carlos@email.com'),
('Ana Martínez', '3194445566', 'Calle 8 #3-5', 'ana@email.com');

-- Insertar productos
INSERT INTO tienda.productos (nombre, precio, stock, id_categoria, id_proveedor) VALUES
('Leche Entera 1L', 4500, 50, 1, 1),
('Arroz Blanco 500g', 3000, 100, 3, 2),
('Pan Integral', 2500, 30, 2, 3),
('Queso Campesino', 8000, 20, 1, 1),
('Lentejas 500g', 4000, 40, 3, 2);

-- EJERCICIOS REALIZADOS

-- EJERCICIO 1: Aumentar precio de todos los productos en 10%
UPDATE tienda.productos
SET precio = precio * 1.10;

-- Verificar resultado
SELECT nombre, precio FROM tienda.productos;

-- =========================================

-- EJERCICIO 2: Aumentar precio del arroz en $4000
UPDATE tienda.productos
SET precio = precio + 4000
WHERE nombre = 'Arroz Blanco 500g';

-- Verificar resultado
SELECT nombre, precio FROM tienda.productos WHERE nombre LIKE '%Arroz%';

-- =========================================

-- EJERCICIO 3: Aumentar stock del pan en 10 unidades
UPDATE tienda.productos
SET stock = stock + 10
WHERE nombre = 'Pan Integral';

-- Verificar resultado
SELECT nombre, stock FROM tienda.productos WHERE nombre = 'Pan Integral';

-- =========================================

-- EJERCICIO 4: Cambiar teléfono del proveedor Mayorista Central
UPDATE tienda.proveedores
SET telefono = '3209998877'
WHERE nombre = 'Mayorista Central';

-- Verificar resultado
SELECT nombre, telefono FROM tienda.proveedores WHERE nombre = 'Mayorista Central';

-- =========================================

-- EJERCICIO 5: Corregir nombre de producto (Leche)
UPDATE tienda.productos
SET nombre = 'Leche Entera Premium 1L'
WHERE nombre = 'Leche Entera 1L';

-- Verificar resultado
SELECT id_producto, nombre FROM tienda.productos;

-- =========================================

-- EJERCICIO 6: Crear encabezado de venta
-- Juan Pérez (id_cliente=1) compra 2 Leches y 1 Arroz
INSERT INTO tienda.ventas (id_cliente, total)
VALUES (1, 0);

-- Ver el ID de la venta creada
SELECT id_venta, fecha, id_cliente FROM tienda.ventas ORDER BY id_venta DESC LIMIT 1;

-- =========================================

-- EJERCICIO 7: Agregar detalle de la venta
-- Primero consultar precios actuales
SELECT id_producto, nombre, precio FROM tienda.productos 
WHERE nombre IN ('Leche Entera Premium 1L', 'Arroz Blanco 500g');

-- Insertar detalle (ajustar precios según resultado anterior)
INSERT INTO tienda.detalle_ventas (id_venta, id_producto, cantidad, precio_unitario, subtotal)
VALUES 
(1, 1, 2, 4950, 9900),  -- 2 Leches (precio después del 10%)
(1, 2, 1, 7300, 7300);  -- 1 Arroz (precio después de 10% + 4000)

-- Actualizar total de la venta
UPDATE tienda.ventas
SET total = (SELECT SUM(subtotal) FROM tienda.detalle_ventas WHERE id_venta = 1)
WHERE id_venta = 1;

-- Ver venta completa
SELECT v.id_venta, c.nombre AS cliente, v.fecha, v.total
FROM tienda.ventas v
JOIN tienda.clientes c ON v.id_cliente = c.id_cliente
WHERE v.id_venta = 1;


-- EJERCICIO 8: Intentar eliminar cliente con ventas (debe dar error)
DELETE FROM tienda.clientes WHERE id_cliente = 1;
-- RESULTADO ESPERADO: ERROR por FK constraint (ON DELETE RESTRICT)


-- EJERCICIO 9: Eliminar cliente sin ventas
-- Ver clientes sin ventas
SELECT c.id_cliente, c.nombre
FROM tienda.clientes c
LEFT JOIN tienda.ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;

-- Eliminar cliente sin ventas (Ana Martínez, id=4)
DELETE FROM tienda.clientes WHERE id_cliente = 4;

-- Verificar eliminación
SELECT * FROM tienda.clientes;
