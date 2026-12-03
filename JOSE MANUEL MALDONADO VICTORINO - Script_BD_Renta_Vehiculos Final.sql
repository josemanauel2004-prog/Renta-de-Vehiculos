-- BASE DE DATOS SISTEMA DE RENTA DE VEHICULOS
-- PostgreSQL. Ejecutar en una base de datos de practica vacia.
-- Estructura de referencia: seis tablas; restricciones adicionales con ALTER TABLE.

-- 1. CREACION DE TABLAS (PK y FK)
CREATE TABLE clientes (
    id_cliente INTEGER GENERATED ALWAYS AS IDENTITY,
    nombre VARCHAR(100),
    correo VARCHAR(120),
    telefono VARCHAR(20),
    CONSTRAINT pk_clientes PRIMARY KEY (id_cliente)
);

CREATE TABLE categorias (
    id_categoria INTEGER GENERATED ALWAYS AS IDENTITY,
    nombre_categoria VARCHAR(60),
    descripcion VARCHAR(200),
    CONSTRAINT pk_categorias PRIMARY KEY (id_categoria)
);

CREATE TABLE vehiculos (
    id_vehiculo INTEGER GENERATED ALWAYS AS IDENTITY,
    id_categoria INTEGER,
    marca VARCHAR(60),
    modelo VARCHAR(60),
    anio INTEGER,
    placas VARCHAR(15),
    precio_diario NUMERIC(10,2),
    disponibilidad VARCHAR(30),
    CONSTRAINT pk_vehiculos PRIMARY KEY (id_vehiculo),
    CONSTRAINT fk_vehiculos_categorias FOREIGN KEY (id_categoria)
        REFERENCES categorias(id_categoria)
);

CREATE TABLE reservaciones (
    id_reservacion INTEGER GENERATED ALWAYS AS IDENTITY,
    id_cliente INTEGER,
    fecha_inicio DATE,
    fecha_devolucion DATE,
    estado VARCHAR(20),
    fecha_registro DATE,
    CONSTRAINT pk_reservaciones PRIMARY KEY (id_reservacion),
    CONSTRAINT fk_reservaciones_clientes FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
);

CREATE TABLE detalle_reservacion (
    id_detalle INTEGER GENERATED ALWAYS AS IDENTITY,
    id_reservacion INTEGER,
    id_vehiculo INTEGER,
    precio_acordado NUMERIC(10,2),
    CONSTRAINT pk_detalle_reservacion PRIMARY KEY (id_detalle),
    CONSTRAINT fk_detalle_reservacion_reservaciones FOREIGN KEY (id_reservacion)
        REFERENCES reservaciones(id_reservacion),
    CONSTRAINT fk_detalle_reservacion_vehiculos FOREIGN KEY (id_vehiculo)
        REFERENCES vehiculos(id_vehiculo)
);

CREATE TABLE pagos (
    id_pago INTEGER GENERATED ALWAYS AS IDENTITY,
    id_reservacion INTEGER,
    fecha_pago DATE,
    importe NUMERIC(10,2),
    metodo_pago VARCHAR(40),
    CONSTRAINT pk_pagos PRIMARY KEY (id_pago),
    CONSTRAINT fk_pagos_reservaciones FOREIGN KEY (id_reservacion)
        REFERENCES reservaciones(id_reservacion)
);

-- 2. RESTRICCIONES CON ALTER TABLE
-- Clientes: nombre y correo obligatorios; correo unico.
ALTER TABLE clientes ALTER COLUMN nombre SET NOT NULL;
ALTER TABLE clientes ALTER COLUMN correo SET NOT NULL;
ALTER TABLE clientes ADD CONSTRAINT uq_clientes_correo UNIQUE (correo);

-- Vehiculos: placas obligatorias y unicas; precio positivo; anio en rango.
ALTER TABLE vehiculos ALTER COLUMN placas SET NOT NULL;
ALTER TABLE vehiculos ADD CONSTRAINT uq_vehiculos_placas UNIQUE (placas);
ALTER TABLE vehiculos ALTER COLUMN precio_diario SET NOT NULL;
ALTER TABLE vehiculos ADD CONSTRAINT chk_vehiculos_precio CHECK (precio_diario > 0);
-- Rango didactico propuesto: ajustar los limites si el docente lo requiere.
ALTER TABLE vehiculos ADD CONSTRAINT chk_vehiculos_anio CHECK (anio BETWEEN 1980 AND 2030);

-- Reservaciones: fechas obligatorias y coherentes; estado predeterminado y valido.
ALTER TABLE reservaciones ALTER COLUMN id_cliente SET NOT NULL;
ALTER TABLE reservaciones ALTER COLUMN fecha_inicio SET NOT NULL;
ALTER TABLE reservaciones ALTER COLUMN fecha_devolucion SET NOT NULL;
ALTER TABLE reservaciones ADD CONSTRAINT chk_reservaciones_fechas
    CHECK (fecha_devolucion >= fecha_inicio);
ALTER TABLE reservaciones ALTER COLUMN estado SET DEFAULT 'Pendiente';
ALTER TABLE reservaciones ADD CONSTRAINT chk_reservaciones_estado
    CHECK (estado IN ('Pendiente', 'Confirmada', 'En curso', 'Finalizada', 'Cancelada'));

-- Detalle: se requiere una reservacion y un vehiculo existentes.
ALTER TABLE detalle_reservacion ALTER COLUMN id_reservacion SET NOT NULL;
ALTER TABLE detalle_reservacion ALTER COLUMN id_vehiculo SET NOT NULL;

-- Pagos: importe positivo y metodo obligatorio.
ALTER TABLE pagos ALTER COLUMN importe SET NOT NULL;
ALTER TABLE pagos ADD CONSTRAINT chk_pagos_importe CHECK (importe > 0);
ALTER TABLE pagos ALTER COLUMN metodo_pago SET NOT NULL;


-- 3. INSERCION DE DATOS DE PRUEBA
-- Se insertan 15 registros en cada tabla solicitada.
-- No se incluyen los campos IDENTITY: PostgreSQL genera los identificadores.

-- 3.1. Categorias (15 registros)
INSERT INTO categorias (nombre_categoria, descripcion) VALUES
('Economico', 'Vehiculos compactos para recorridos urbanos'),
('Compacto', 'Vehiculos pequeños de bajo consumo'),
('Sedan', 'Vehiculos de cuatro puertas para uso diario'),
('SUV', 'Vehiculos utilitarios deportivos'),
('Camioneta', 'Vehiculos para carga ligera y pasajeros'),
('Lujo', 'Vehiculos de gama alta y equipamiento premium'),
('Deportivo', 'Vehiculos con enfoque en rendimiento'),
('Hibrido', 'Vehiculos que combinan motor electrico y gasolina'),
('Electrico', 'Vehiculos impulsados por energia electrica'),
('Minivan', 'Vehiculos amplios para familias o grupos'),
('Pickup', 'Vehiculos con caja de carga'),
('Convertible', 'Vehiculos con techo descapotable'),
('Van', 'Vehiculos para transporte de pasajeros'),
('Todoterreno', 'Vehiculos preparados para caminos dificiles'),
('Familiar', 'Vehiculos espaciosos para viajes familiares');

-- 3.2. Clientes (15 registros)
INSERT INTO clientes (nombre, correo, telefono) VALUES
('Ana Lopez Garcia', 'ana.lopez@email.com', '8671000001'),
('Carlos Martinez Ruiz', 'carlos.martinez@email.com', '8671000002'),
('Sofia Hernandez Cruz', 'sofia.hernandez@email.com', '8671000003'),
('Diego Ramirez Torres', 'diego.ramirez@email.com', '8671000004'),
('Valeria Gonzalez Perez', 'valeria.gonzalez@email.com', '8671000005'),
('Jorge Sanchez Flores', 'jorge.sanchez@email.com', '8671000006'),
('Fernanda Diaz Morales', 'fernanda.diaz@email.com', '8671000007'),
('Miguel Torres Castillo', 'miguel.torres@email.com', '8671000008'),
('Daniela Flores Reyes', 'daniela.flores@email.com', '8671000009'),
('Ricardo Cruz Mendoza', 'ricardo.cruz@email.com', '8671000010'),
('Mariana Perez Silva', 'mariana.perez@email.com', '8671000011'),
('Alejandro Ruiz Navarro', 'alejandro.ruiz@email.com', '8671000012'),
('Paola Mendoza Rios', 'paola.mendoza@email.com', '8671000013'),
('Andres Castillo Vega', 'andres.castillo@email.com', '8671000014'),
('Lucia Reyes Ortiz', 'lucia.reyes@email.com', '8671000015');

-- 3.3. Vehiculos (15 registros)
-- La categoria se busca por nombre para no depender de que sus IDs sean consecutivos.
INSERT INTO vehiculos
    (id_categoria, marca, modelo, anio, placas, precio_diario, disponibilidad)
VALUES
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Economico'), 'Nissan', 'March', 2022, 'NLD-101-A', 650.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Compacto'), 'Chevrolet', 'Aveo', 2023, 'NLD-102-A', 720.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Sedan'), 'Toyota', 'Corolla', 2024, 'NLD-103-A', 950.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'SUV'), 'Kia', 'Sportage', 2023, 'NLD-104-A', 1350.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Camioneta'), 'Ford', 'Ranger', 2022, 'NLD-105-A', 1600.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Lujo'), 'BMW', 'Serie 3', 2024, 'NLD-106-A', 2800.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Deportivo'), 'Ford', 'Mustang', 2023, 'NLD-107-A', 3200.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Hibrido'), 'Toyota', 'Prius', 2024, 'NLD-108-A', 1450.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Electrico'), 'BYD', 'Dolphin', 2024, 'NLD-109-A', 1550.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Minivan'), 'Honda', 'Odyssey', 2022, 'NLD-110-A', 1900.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Pickup'), 'Toyota', 'Hilux', 2023, 'NLD-111-A', 1750.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Convertible'), 'Mazda', 'MX-5', 2021, 'NLD-112-A', 2300.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Van'), 'Mercedes-Benz', 'Sprinter', 2022, 'NLD-113-A', 2100.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Todoterreno'), 'Jeep', 'Wrangler', 2023, 'NLD-114-A', 2500.00, 'Disponible'),
((SELECT id_categoria FROM categorias WHERE nombre_categoria = 'Familiar'), 'Volkswagen', 'Tiguan', 2024, 'NLD-115-A', 1650.00, 'Disponible');

-- 4. CONSULTAS PARA VERIFICAR LOS REGISTROS INSERTADOS
SELECT * FROM categorias ORDER BY id_categoria;
SELECT * FROM clientes ORDER BY id_cliente;
SELECT * FROM vehiculos ORDER BY id_vehiculo;

-- FIN DEL SCRIPT
