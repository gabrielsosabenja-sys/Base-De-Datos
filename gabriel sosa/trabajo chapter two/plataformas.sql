CREATE DATABASE IF NOT EXISTS TiendaVideojuegos;
USE TiendaVideojuegos;

CREATE TABLE Plataformas (
   id_plataforma INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Generos (
    id_genero INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Desarrolladores (
    id_desarrollador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    pais_origen VARCHAR(50)
);

CREATE TABLE Editores (
    id_editor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    sitio_web VARCHAR(255)
);

CREATE TABLE Juegos (
    id_juego INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(150) NOT NULL,
    id_desarrollador INT NOT NULL,
    id_editor INT NOT NULL,
    id_genero INT NOT NULL,
    fecha_lanzamiento DATE,
    clasificacion_edades VARCHAR(10),
    FOREIGN KEY (id_desarrollador) REFERENCES Desarrolladores(id_desarrollador),
    FOREIGN KEY (id_editor) REFERENCES Editores(id_editor),
    FOREIGN KEY (id_genero) REFERENCES Generos(id_genero)
);

CREATE TABLE Juego_Plataforma (
    id_juego_plataforma INT AUTO_INCREMENT PRIMARY KEY,
    id_juego INT NOT NULL,
    id_plataforma INT NOT NULL,
    precio DECIMAL(10, 2) NOT NULL,
    stock INT NOT NULL DEFAULT 0,
    FOREIGN KEY (id_juego) REFERENCES Juegos(id_juego),
    FOREIGN KEY (id_plataforma) REFERENCES Plataformas(id_plataforma),
    UNIQUE (id_juego, id_plataforma),
    fecha_lanzamiento DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    fecha_registro DATE NOT NULL
);

CREATE TABLE Metodos_Pago (
    id_metodo_pago INT AUTO_INCREMENT PRIMARY KEY,
    nombre_metodo VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_metodo_pago INT NOT NULL,
    fecha_venta DATETIME NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES Clientes(id_cliente),
    FOREIGN KEY (id_metodo_pago) REFERENCES Metodos_Pago(id_metodo_pago)
);

CREATE TABLE Detalle_Ventas (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_juego_plataforma INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES Ventas(id_venta),
    FOREIGN KEY (id_juego_plataforma) REFERENCES Juego_Plataforma(id_juego_plataforma)
);

CREATE TABLE Resenas (
    id_resena INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_juego INT NOT NULL,
    calificacion INT NOT NULL,
    comentario TEXT,
    fecha_resena DATE NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES Clientes(id_cliente),
    FOREIGN KEY (id_juego) REFERENCES Juegos(id_juego),
    CHECK (calificacion BETWEEN 1 AND 5)
);

USE TiendaVideojuegos;


SELECT 
    nombre, 
    apellido, 
    email
FROM Clientes
WHERE id_cliente IN (
    SELECT v.id_cliente
    FROM Ventas v
    JOIN Detalle_Ventas dv ON v.id_venta = dv.id_venta
    JOIN Juego_Plataforma jp ON dv.id_juego_plataforma = jp.id_juego_plataforma
    JOIN Juegos j ON jp.id_juego = j.id_juego
    WHERE j.id_genero = (
        SELECT id_genero 
        FROM Generos 
        WHERE nombre = 'RPG'
    )
);

SELECT 
    c.nombre, 
    c.apellido, 
    HistorialGastos.TotalGastado
FROM Clientes c
JOIN (
    SELECT id_cliente, SUM(total) AS TotalGastado
    FROM Ventas
    GROUP BY id_cliente
) AS HistorialGastos ON c.id_cliente = HistorialGastos.id_cliente
WHERE HistorialGastos.TotalGastado > 150.00;

SELECT 
    j.id_juego,
    j.titulo
FROM Juegos j
WHERE NOT EXISTS (
    SELECT 1
    FROM Resenas r
    WHERE r.id_juego = j.id_juego
);


SELECT 
    j.titulo,
    IFNULL((
        SELECT SUM(dv.cantidad)
        FROM Detalle_Ventas dv
        JOIN Juego_Plataforma jp ON dv.id_juego_plataforma = jp.id_juego_plataforma
        WHERE jp.id_juego = j.id_juego
    ), 0) AS unidades_vendidas_totales
FROM Juegos j
ORDER BY unidades_vendidas_totales DESC;

SELECT nombre, apellido, email, fecha_registro
FROM Clientes
WHERE email LIKE '%@gmail.com'
ORDER BY apellido ASC, nombre ASC;

SELECT titulo, clasificacion_edades, fecha_lanzamiento
FROM Juegos
WHERE clasificacion_edades IN ('M', 'T')
ORDER BY fecha_lanzamiento DESC;

SELECT 
    c.id_cliente,
    CONCAT(c.nombre, ' ', c.apellido) AS cliente,
    COUNT(v.id_venta) AS total_compras,
    SUM(v.total) AS total_gastado
FROM Clientes c
INNER JOIN Ventas v ON c.id_cliente = v.id_cliente
GROUP BY c.id_cliente, c.nombre, c.apellido
HAVING SUM(v.total) > 100.00
ORDER BY total_gastado DESC;

SELECT nombre, 'Desarrollador' AS tipo_entidad
FROM Desarrolladores
UNION
SELECT nombre, 'Editor' AS tipo_entidad
FROM Editores
ORDER BY nombre ASC;

SELECT 
    j.titulo, 
    p.nombre AS plataforma, 
    jp.precio
FROM Juegos j
INNER JOIN Juego_Plataforma jp ON j.id_juego = jp.id_juego
INNER JOIN Plataformas p ON jp.id_plataforma = p.id_plataforma
WHERE jp.precio > (
    SELECT AVG(precio) 
    FROM Juego_Plataforma
)
ORDER BY jp.precio DESC;


CREATE OR REPLACE VIEW Vista_Rendimiento_Juegos AS
SELECT 
    j.id_juego,
    j.titulo,
    g.nombre AS genero,
    IFNULL(SUM(dv.cantidad), 0) AS unidades_vendidas,
    IFNULL(ROUND(SUM(dv.cantidad * dv.precio_unitario), 2), 0.00) AS ingresos_totales
FROM Juegos j
INNER JOIN Generos g ON j.id_genero = g.id_genero
LEFT JOIN Juego_Plataforma jp ON j.id_juego = jp.id_juego
LEFT JOIN Detalle_Ventas dv ON jp.id_juego_plataforma = dv.id_juego_plataforma
GROUP BY j.id_juego, j.titulo, g.nombre;

CREATE OR REPLACE VIEW Vista_Promedio_Calificaciones AS
SELECT 
    j.id_juego,
    j.titulo,
    COUNT(r.id_resena) AS total_resenas,
    IFNULL(ROUND(AVG(r.calificacion), 1), 0.0) AS calificacion_promedio
FROM Juegos j
LEFT JOIN Resenas r ON j.id_juego = r.id_juego
GROUP BY j.id_juego, j.titulo;


TRUNCATE TABLE Resenas;

-- 1. Insertar Plataformas
INSERT INTO Plataformas (nombre, fecha_creacion) VALUES 
('PC', curdate()),
('PlayStation 5', curdate()),
('Xbox Series X', curdate()),
('Nintendo Switch', curdate());

-- 2. Insertar Generos
INSERT INTO Generos (nombre) VALUES 
('RPG'),
('Acción'),
('Aventura'),
('Estrategia');

-- 3. Insertar Desarrolladores
INSERT INTO Desarrolladores (nombre, pais_origen) VALUES 
('CD Projekt Red', 'Polonia'),
('FromSoftware', 'Japón'),
('Nintendo', 'Japón'),
('Larian Studios', 'Bélgica');

-- 4. Insertar Editores
INSERT INTO Editores (nombre, sitio_web) VALUES 
('CD Projekt', 'https://www.cdprojekt.com'),
('Bandai Namco', 'https://www.bandainamcoent.com'),
('Nintendo Co.', 'https://www.nintendo.com'),
('Larian Publishing', 'https://larian.com');

-- 5. Insertar Juegos
INSERT INTO Juegos (titulo, id_desarrollador, id_editor, id_genero, fecha_lanzamiento, clasificacion_edades) VALUES 
('The Witcher 3: Wild Hunt', 1, 1, 1, '2015-05-19', 'M'),
('Elden Ring', 2, 2, 2, '2022-02-25', 'M'),
('The Legend of Zelda: Tears of the Kingdom', 3, 3, 3, '2023-05-12', 'T'),
('Baldurs Gate 3', 4, 4, 1, '2023-08-03', 'M');

-- 6. Insertar Relación Juego_Plataforma (Precios y Stock)
INSERT INTO Juego_Plataforma (id_juego, id_plataforma, precio, stock, fecha_lanzamiento) VALUES 
(1, 1, 29.99, 50, curdate()), -- The Witcher 3 para PC
(1, 2, 39.99, 30, curdate()), -- The Witcher 3 para PS5
(2, 2, 59.99, 25, curdate()), -- Elden Ring para PS5
(2, 3, 59.99, 20, curdate()), -- Elden Ring para Xbox
(3, 4, 69.99, 40, curdate()), -- Zelda para Switch
(4, 1, 49.99, 60, curdate()), -- Baldurs Gate 3 para PC
(4, 2, 59.99, 15, curdate()); -- Baldurs Gate 3 para PS5

-- 7. Insertar Clientes
INSERT INTO Clientes (nombre, apellido, email, fecha_registro) VALUES 
('Carlos', 'Gómez', 'carlos.gomez@gmail.com', '2025-01-10'),
('Ana', 'Pérez', 'ana.perez@yahoo.com', '2025-02-15'),
('Lucía', 'Martínez', 'lucia.martinez@gmail.com', '2025-03-01'),
('Marcos', 'Silva', 'marcos.silva@hotmail.com', '2025-03-05');

-- 8. Insertar Métodos de Pago
INSERT INTO Metodos_Pago (nombre_metodo) VALUES 
('Tarjeta de Crédito'),
('PayPal'),
('Transferencia Bancaria');

-- 9. Insertar Ventas (Totales calculados para superar los filtros de tus consultas: > $100 y > $150)
INSERT INTO Ventas (id_cliente, id_metodo_pago, fecha_venta, total) VALUES 
(1, 1, '2026-01-15 14:30:00', 119.98), -- Carlos compra más de 100
(1, 2, '2026-02-01 18:00:00', 59.99),  -- Carlos acumula más de 150 en total
(2, 1, '2026-02-10 11:15:00', 129.98), -- Ana compra más de 100
(3, 3, '2026-02-20 09:45:00', 49.99);  -- Lucía compra menos de 100

-- 10. Insertar Detalle de Ventas
INSERT INTO Detalle_Ventas (id_venta, id_juego_plataforma, cantidad, precio_unitario) VALUES 
(1, 3, 1, 59.99), -- Venta 1: Elden Ring PS5
(1, 4, 1, 59.99), -- Venta 1: Elden Ring Xbox
(2, 7, 1, 59.99), -- Venta 2: Baldurs Gate 3 PS5
(3, 5, 1, 69.99), -- Venta 3: Zelda Switch
(3, 1, 1, 29.99), -- Venta 3: The Witcher 3 PC
(4, 6, 1, 49.99); -- Venta 4: Baldurs Gate 3 PC

-- 11. Insertar Reseñas (Dejamos un juego sin reseñas, por ejemplo el ID 3 'Zelda', para probar tu consulta NOT EXISTS)
INSERT INTO Resenas (id_cliente, id_juego, calificacion, comentario, fecha_resena) VALUES 
(1, 1, 5, 'Una obra maestra absoluta.', '2026-01-16'),
(2, 1, 4, 'Muy buen juego, aunque largo.', '2026-01-18'),
(1, 2, 5, 'Desafiante y hermoso.', '2026-02-02'),
(3, 4, 5, 'El mejor RPG de los últimos años.', '2026-02-22');