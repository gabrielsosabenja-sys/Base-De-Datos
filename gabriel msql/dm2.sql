DROP DATABASE IF EXISTS TiendaVideojuegos;
CREATE DATABASE IF NOT EXISTS TiendaVideojuegos;
USE TiendaVideojuegos;


CREATE TABLE IF NOT EXISTS Plataformas (
    id_plataforma INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE, 
    fecha_creacion DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS Generos (
    id_genero INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Desarrolladores (
    id_desarrollador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    pais_origen VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS Editores (
    id_editor INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL UNIQUE,
    sitio_web VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS Juegos (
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

CREATE TABLE IF NOT EXISTS Juego_Plataforma (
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

CREATE TABLE IF NOT EXISTS Clientes (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    fecha_registro DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS Metodos_Pago (
    id_metodo_pago INT AUTO_INCREMENT PRIMARY KEY,
    nombre_metodo VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Ventas (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_metodo_pago INT NOT NULL,
    fecha_venta DATETIME NOT NULL,
    total DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_cliente) REFERENCES Clientes(id_cliente),
    FOREIGN KEY (id_metodo_pago) REFERENCES Metodos_Pago(id_metodo_pago)
);

CREATE TABLE IF NOT EXISTS Detalle_Ventas (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_juego_plataforma INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (id_venta) REFERENCES Ventas(id_venta),
    FOREIGN KEY (id_juego_plataforma) REFERENCES Juego_Plataforma(id_juego_plataforma)
);

CREATE TABLE IF NOT EXISTS Resenas (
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


INSERT INTO Plataformas (nombre, fecha_creacion) VALUES 
('PC', CURDATE()),
('PlayStation 5', CURDATE()),
('Xbox Series X', CURDATE()),
('Nintendo Switch', CURDATE()),
('PlayStation 4', CURDATE()),
('Xbox One', CURDATE());

INSERT INTO Generos (nombre) VALUES 
('RPG'), ('Acción'), ('Aventura'), ('Estrategia'), ('Deportes'), ('Terror');

INSERT INTO Desarrolladores (nombre, pais_origen) VALUES 
('CD Projekt Red', 'Polonia'),
('FromSoftware', 'Japón'),
('Nintendo', 'Japón'),
('Larian Studios', 'Bélgica'),
('Rockstar North', 'Reino Unido'),
('Ubisoft Montreal', 'Canadá');

INSERT INTO Editores (nombre, sitio_web) VALUES 
('CD Projekt', 'https://www.cdprojekt.com'),
('Bandai Namco', 'https://www.bandainamcoent.com'),
('Nintendo Co.', 'https://www.nintendo.com'),
('Larian Publishing', 'https://larian.com'),
('Take-Two Interactive', 'https://www.take2games.com'),
('Ubisoft', 'https://www.ubisoft.com');

INSERT INTO Juegos (titulo, id_desarrollador, id_editor, id_genero, fecha_lanzamiento, clasificacion_edades) VALUES 
('The Witcher 3: Wild Hunt', 1, 1, 1, '2015-05-19', 'M'),
('Elden Ring', 2, 2, 2, '2022-02-25', 'M'),
('The Legend of Zelda: Tears of the Kingdom', 3, 3, 3, '2023-05-12', 'T'),
('Baldurs Gate 3', 4, 4, 1, '2023-08-03', 'M'),
('Grand Theft Auto V', 5, 5, 2, '2013-09-17', 'M'),
('Assassin\'s Creed Valhalla', 6, 6, 2, '2020-11-10', 'M');

INSERT INTO Juego_Plataforma (id_juego, id_plataforma, precio, stock, fecha_lanzamiento) VALUES 
(1, 1, 29.99, 50, CURDATE()),
(1, 2, 39.99, 30, CURDATE()),
(2, 2, 59.99, 25, CURDATE()),
(2, 3, 59.99, 20, CURDATE()),
(3, 4, 69.99, 40, CURDATE()),
(4, 1, 49.99, 60, CURDATE()),
(4, 2, 59.99, 15, CURDATE()),
(5, 5, 29.99, 45, CURDATE());

INSERT INTO Clientes (nombre, apellido, email, fecha_registro) VALUES 
('Carlos', 'Gómez', 'carlos.gomez@gmail.com', '2025-01-10'),
('Ana', 'Pérez', 'ana.perez@yahoo.com', '2025-02-15'),
('Lucía', 'Martínez', 'lucia.martinez@gmail.com', '2025-03-01'),
('Marcos', 'Silva', 'marcos.silva@hotmail.com', '2025-03-05'),
('Diego', 'Rodríguez', 'diego.rodriguez@gmail.com', '2025-03-10'),
('Sofía', 'Fernández', 'sofia.fernandez@gmail.com', '2025-03-12');

INSERT INTO Metodos_Pago (nombre_metodo) VALUES 
('Tarjeta de Crédito'), ('PayPal'), ('Transferencia Bancaria'), 
('Tarjeta de Débito'), ('Mercado Pago'), ('Efectivo');

INSERT INTO Ventas (id_cliente, id_metodo_pago, fecha_venta, total) VALUES 
(1, 1, '2026-01-15 14:30:00', 119.98),
(1, 2, '2026-02-01 18:00:00', 59.99),
(2, 1, '2026-02-10 11:15:00', 129.98),
(3, 3, '2026-02-20 09:45:00', 49.99),
(5, 4, '2026-02-25 10:00:00', 59.99),
(6, 5, '2026-02-26 15:30:00', 29.99);

INSERT INTO Detalle_Ventas (id_venta, id_juego_plataforma, cantidad, precio_unitario) VALUES 
(1, 3, 1, 59.99), (1, 4, 1, 59.99), (2, 7, 1, 59.99), (3, 5, 1, 69.99), 
(3, 1, 1, 29.99), (4, 6, 1, 49.99), (5, 3, 1, 59.99), (6, 8, 1, 29.99);

INSERT INTO Resenas (id_cliente, id_juego, calificacion, comentario, fecha_resena) VALUES 
(1, 1, 5, 'Una obra maestra absoluta.', '2026-01-16'),
(2, 1, 4, 'Muy buen juego, aunque largo.', '2026-01-18'),
(1, 2, 5, 'Desafiante y hermoso.', '2026-02-02'),
(3, 4, 5, 'El mejor RPG de los últimos años.', '2026-02-22'),
(5, 5, 4, 'Excelente juego de acción.', '2026-02-26'),
(6, 6, 4, 'Gran apartado gráfico e historia.', '2026-02-27');

INSERT INTO Juegos (titulo, id_desarrollador, id_editor, id_genero, fecha_lanzamiento, clasificacion_edades)
VALUES
('Cyberpunk 2077',
    (SELECT id_desarrollador FROM Desarrolladores WHERE nombre = 'CD Projekt Red'),
    (SELECT id_editor FROM Editores WHERE nombre = 'CD Projekt'),
    (SELECT id_genero FROM Generos WHERE nombre = 'RPG'),
    '2020-12-10', 'M'),
('Dark Souls III',
    (SELECT id_desarrollador FROM Desarrolladores WHERE nombre = 'FromSoftware'),
    (SELECT id_editor FROM Editores WHERE nombre = 'Bandai Namco'),
    (SELECT id_genero FROM Generos WHERE nombre = 'Acción'),
    '2016-04-12', 'M'),
('Super Mario Odyssey',
    (SELECT id_desarrollador FROM Desarrolladores WHERE nombre = 'Nintendo'),
    (SELECT id_editor FROM Editores WHERE nombre = 'Nintendo Co.'),
    (SELECT id_genero FROM Generos WHERE nombre = 'Aventura'),
    '2017-10-27', 'E10+'),
('Far Cry 6',
    (SELECT id_desarrollador FROM Desarrolladores WHERE nombre = 'Ubisoft Montreal'),
    (SELECT id_editor FROM Editores WHERE nombre = 'Ubisoft'),
    (SELECT id_genero FROM Generos WHERE nombre = 'Acción'),
    '2021-10-07', 'M');

UPDATE Juego_Plataforma
SET precio = ROUND(precio * 1.15, 2)
WHERE id_juego IN (
    SELECT id_juego
    FROM Juegos
    WHERE id_desarrollador = (SELECT id_desarrollador FROM Desarrolladores WHERE nombre = 'FromSoftware')
);

DELETE FROM Resenas
WHERE id_juego IN (
    SELECT id_juego
    FROM Juegos
    WHERE id_desarrollador = (SELECT id_desarrollador FROM Desarrolladores WHERE nombre = 'CD Projekt Red')
);