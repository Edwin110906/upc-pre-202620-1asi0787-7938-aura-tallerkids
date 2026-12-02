-- ============================================================================
-- Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
-- Archivo: 01_sqlserver_creacion_bd.sql
-- Descripción: Creación de TallerKidsDB y sus 16 tablas normalizadas en 3FN.
-- Requisitos: Ejecutar sobre una instancia nueva donde TallerKidsDB no exista.
-- ============================================================================

CREATE DATABASE TallerKidsDB;
GO
USE TallerKidsDB;
GO

CREATE TABLE EstadosUsuarios (
    id_estado INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Usuarios (
    id_usuario INT IDENTITY(1,1) PRIMARY KEY,
    id_estado INT NOT NULL,
    correo VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL, -- Campo destinado a almacenar hash de contraseña
    fecha_registro DATETIME NOT NULL DEFAULT GETDATE(),
    tipo_usuario VARCHAR(30) NOT NULL CHECK (tipo_usuario IN ('Padre', 'Propietario')),
    CONSTRAINT FK_Usuarios_Estados FOREIGN KEY (id_estado) REFERENCES EstadosUsuarios(id_estado)
);

CREATE TABLE PadresFamilias (
    id_padre INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario INT NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT FK_Padres_Usuarios FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario)
);

CREATE TABLE Hijos (
    id_hijo INT IDENTITY(1,1) PRIMARY KEY,
    id_padre INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    fecha_nacimiento DATE NOT NULL, -- Sin columna edad redundante; se calcula dinámicamente
    CONSTRAINT FK_Hijos_Padres FOREIGN KEY (id_padre) REFERENCES PadresFamilias(id_padre)
);

CREATE TABLE Intereses (
    id_interes INT IDENTITY(1,1) PRIMARY KEY,
    nombre_interes VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NULL
);

CREATE TABLE HijosIntereses (
    id_hijo INT NOT NULL,
    id_interes INT NOT NULL,
    PRIMARY KEY (id_hijo, id_interes),
    CONSTRAINT FK_HI_Hijos FOREIGN KEY (id_hijo) REFERENCES Hijos(id_hijo),
    CONSTRAINT FK_HI_Intereses FOREIGN KEY (id_interes) REFERENCES Intereses(id_interes)
);

CREATE TABLE PropietariosTalleres (
    id_propietario INT IDENTITY(1,1) PRIMARY KEY,
    id_usuario INT NOT NULL UNIQUE,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL UNIQUE,
    tipo_documento VARCHAR(20) NOT NULL CHECK (tipo_documento IN ('DNI', 'CE', 'RUC')),
    numero_documento VARCHAR(20) NOT NULL UNIQUE,
    CONSTRAINT FK_Propietarios_Usuarios FOREIGN KEY (id_usuario) REFERENCES Usuarios(id_usuario)
);

CREATE TABLE Categorias (
    id_categoria INT IDENTITY(1,1) PRIMARY KEY,
    nombre_categoria VARCHAR(100) NOT NULL UNIQUE,
    descripcion VARCHAR(255) NULL
);

CREATE TABLE EstadosTalleres (
    id_estado INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE Talleres (
    id_taller INT IDENTITY(1,1) PRIMARY KEY,
    id_propietario INT NULL, -- Permite NULL para perfiles generados en estado 'No reclamado' (RN-008)
    id_categoria INT NOT NULL,
    id_estado INT NOT NULL,
    nombre VARCHAR(150) NOT NULL,
    descripcion VARCHAR(500) NULL,
    edad_minima INT NOT NULL CHECK (edad_minima >= 4),
    edad_maxima INT NOT NULL,
    distrito VARCHAR(100) NOT NULL,
    direccion VARCHAR(255) NOT NULL,
    latitud DECIMAL(9,6) NOT NULL,
    longitud DECIMAL(9,6) NOT NULL,
    telefono_contacto VARCHAR(20) NOT NULL UNIQUE,
    origen_registro VARCHAR(30) NOT NULL CHECK (origen_registro IN ('Manual', 'Automatico')),
    fecha_publicacion DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT CK_Talleres_Edades CHECK (edad_maxima >= edad_minima),
    CONSTRAINT FK_Talleres_Propietarios FOREIGN KEY (id_propietario) REFERENCES PropietariosTalleres(id_propietario),
    CONSTRAINT FK_Talleres_Categorias FOREIGN KEY (id_categoria) REFERENCES Categorias(id_categoria),
    CONSTRAINT FK_Talleres_Estados FOREIGN KEY (id_estado) REFERENCES EstadosTalleres(id_estado)
);

CREATE TABLE Horarios (
    id_horario INT IDENTITY(1,1) PRIMARY KEY,
    id_taller INT NOT NULL,
    dia_semana VARCHAR(20) NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    CONSTRAINT CK_Horarios_Horas CHECK (hora_fin > hora_inicio),
    CONSTRAINT CK_Horarios_Fechas CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT FK_Horarios_Talleres FOREIGN KEY (id_taller) REFERENCES Talleres(id_taller)
);

CREATE TABLE Tarifas (
    id_tarifa INT IDENTITY(1,1) PRIMARY KEY,
    id_taller INT NOT NULL,
    monto DECIMAL(10,2) NOT NULL CHECK (monto >= 0),
    modalidad_cobro VARCHAR(50) NOT NULL,
    fecha_inicio DATETIME NOT NULL,
    fecha_fin DATETIME NULL,
    CONSTRAINT CK_Tarifas_Fechas CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT FK_Tarifas_Talleres FOREIGN KEY (id_taller) REFERENCES Talleres(id_taller)
);

CREATE TABLE Evaluaciones (
    id_evaluacion INT IDENTITY(1,1) PRIMARY KEY,
    id_padre INT NOT NULL,
    id_taller INT NOT NULL,
    calificacion INT NOT NULL CHECK (calificacion BETWEEN 1 AND 5),
    comentario VARCHAR(500) NULL,
    fecha_evaluacion DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Evaluaciones_Padres FOREIGN KEY (id_padre) REFERENCES PadresFamilias(id_padre),
    CONSTRAINT FK_Evaluaciones_Talleres FOREIGN KEY (id_taller) REFERENCES Talleres(id_taller)
);

CREATE TABLE Contactos (
    id_contacto INT IDENTITY(1,1) PRIMARY KEY,
    id_padre INT NOT NULL,
    id_taller INT NOT NULL,
    fecha_hora_contacto DATETIME NOT NULL DEFAULT GETDATE(),
    medio_contacto VARCHAR(50) NOT NULL,
    CONSTRAINT FK_Contactos_Padres FOREIGN KEY (id_padre) REFERENCES PadresFamilias(id_padre),
    CONSTRAINT FK_Contactos_Talleres FOREIGN KEY (id_taller) REFERENCES Talleres(id_taller)
);

CREATE TABLE Busquedas (
    id_busqueda INT IDENTITY(1,1) PRIMARY KEY,
    id_padre INT NOT NULL,
    id_categoria INT NULL, -- Permite NULL cuando la búsqueda no especifica categoría
    texto_busqueda VARCHAR(255) NOT NULL,
    fecha_hora_busqueda DATETIME NOT NULL DEFAULT GETDATE(),
    edad_objetivo INT NULL,
    distrito_detectado VARCHAR(100) NULL,
    precio_maximo DECIMAL(10,2) NULL,
    CONSTRAINT FK_Busquedas_Padres FOREIGN KEY (id_padre) REFERENCES PadresFamilias(id_padre),
    CONSTRAINT FK_Busquedas_Categorias FOREIGN KEY (id_categoria) REFERENCES Categorias(id_categoria)
);

-- id_tarifa se almacena como identificador histórico sin FK hacia Tarifas
-- para permitir auditar eliminaciones (AFTER DELETE) sin errores referenciales.
CREATE TABLE AuditoriaTarifas (
    id_auditoria INT IDENTITY(1,1) PRIMARY KEY,
    id_tarifa INT NOT NULL,
    id_taller INT NOT NULL,
    monto_anterior DECIMAL(10,2) NULL,
    monto_nuevo DECIMAL(10,2) NULL,
    modalidad_anterior VARCHAR(50) NULL,
    modalidad_nueva VARCHAR(50) NULL,
    tipo_operacion VARCHAR(20) NOT NULL CHECK (tipo_operacion IN ('UPDATE', 'DELETE')),
    usuario_bd VARCHAR(100) NOT NULL DEFAULT SUSER_SNAME(),
    fecha_cambio DATETIME NOT NULL DEFAULT GETDATE(),
    CONSTRAINT FK_Auditoria_Talleres FOREIGN KEY (id_taller) REFERENCES Talleres(id_taller)
);
GO