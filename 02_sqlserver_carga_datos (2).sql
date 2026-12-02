-- ============================================================================
-- Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
-- Archivo: 02_sqlserver_carga_datos.sql
-- Descripción: Carga inicial de datos ficticios con fechas explícitas consistentes
--              con MongoDB (4 talleres, 5 evaluaciones, 3 búsquedas).
-- Nota: Las cadenas de password son valores de demostración, no hashes reales.
-- ============================================================================

USE TallerKidsDB;
GO

INSERT INTO EstadosUsuarios (nombre) VALUES ('Activo'), ('Suspendido'), ('Inactivo');
INSERT INTO EstadosTalleres (nombre) VALUES ('No reclamado'), ('Reclamado'), ('Verificado'), ('Inactivo');

INSERT INTO Categorias (nombre_categoria, descripcion) VALUES
('Deportivo', 'Fútbol, natación, vóley, básquet y artes marciales'),
('Artístico', 'Dibujo, pintura, danza, teatro y música'),
('Tecnológico', 'Robótica educativa, programación y diseño 3D'),
('Académico', 'Inglés, reforzamiento matemático y oratoria');

INSERT INTO Usuarios (id_estado, correo, password, fecha_registro, tipo_usuario) VALUES
(1, 'martin.salazar@ejemplo.pe', 'demo_pwd_hash_01', '2026-10-01 09:00:00', 'Padre'),
(1, 'andrea.fuentes@ejemplo.pe', 'demo_pwd_hash_02', '2026-10-02 10:15:00', 'Padre'),
(1, 'lucia.paredes@ejemplo.pe', 'demo_pwd_hash_03', '2026-10-03 11:30:00', 'Padre'),
(1, 'claudia.vega@ejemplo.pe', 'demo_pwd_hash_04', '2026-09-25 08:30:00', 'Propietario'),
(1, 'rodrigo.castro@ejemplo.pe', 'demo_pwd_hash_05', '2026-09-26 09:45:00', 'Propietario'),
(1, 'carlos.mendoza@ejemplo.pe', 'demo_pwd_hash_06', '2026-09-27 14:20:00', 'Propietario');

INSERT INTO PadresFamilias (id_usuario, nombre, apellido, telefono) VALUES
(1, 'Martín', 'Salazar Quispe', '980100101'),
(2, 'Andrea', 'Fuentes Rojas', '980100102'),
(3, 'Lucía', 'Paredes Vargas', '980100103');

INSERT INTO Hijos (id_padre, nombre, apellido, fecha_nacimiento) VALUES
(1, 'Mateo', 'Salazar', '2017-04-12'),
(1, 'Camila', 'Salazar', '2013-08-20'),
(2, 'Valeria', 'Fuentes', '2011-05-15'),
(3, 'Diego', 'Paredes', '2016-02-10');

INSERT INTO Intereses (nombre_interes, descripcion) VALUES
('Fútbol', 'Deporte colectivo formativo'),
('Natación', 'Entrenamiento acuático recreativo y formativo'),
('Pintura', 'Expresión plástica y acuarela'),
('Robótica', 'Construcción y programación básica de robots');

INSERT INTO HijosIntereses (id_hijo, id_interes) VALUES (1,1),(1,2),(2,3),(3,2),(4,4);

INSERT INTO PropietariosTalleres (id_usuario, nombre, apellido, telefono, tipo_documento, numero_documento) VALUES
(4, 'Claudia', 'Vega Morales', '990200201', 'DNI', '40112233'),
(5, 'Rodrigo', 'Castro Silva', '990200202', 'DNI', '40223344'),
(6, 'Carlos', 'Mendoza Ríos', '990200203', 'RUC', '10403344551');

-- 4 talleres (el 4to ilustra un perfil automático 'No reclamado' con id_propietario NULL)
INSERT INTO Talleres (id_propietario, id_categoria, id_estado, nombre, descripcion, edad_minima, edad_maxima, distrito, direccion, latitud, longitud, telefono_contacto, origen_registro, fecha_publicacion) VALUES
(1, 2, 3, 'Taller Creativo Pincelitos', 'Dibujo, pintura y manualidades creativas para niños y adolescentes', 6, 15, 'Ate', 'Av. Nicolás Ayllón 3420, Ate', -12.026410, -76.918250, '990300301', 'Manual', '2026-10-01 10:00:00'),
(2, 1, 3, 'Academia Formativa Gol Ate', 'Clases formativas de fútbol enfocadas en técnica y disciplina', 6, 16, 'Ate', 'Jr. Los Laureles 210, Ate', -12.031820, -76.924110, '990300302', 'Manual', '2026-10-02 11:30:00'),
(3, 3, 3, 'RoboKids Santa Anita', 'Robótica educativa y programación por bloques', 8, 16, 'Santa Anita', 'Av. Los Ruiseñores 540, Santa Anita', -12.043950, -76.971280, '990300303', 'Manual', '2026-10-05 09:00:00'),
(NULL, 1, 1, 'Club Natación Chaclacayo', 'Natación recreativa y estilos básicos para escolares', 6, 16, 'Chaclacayo', 'Av. Nicolás Ayllón Km 24, Chaclacayo', -11.976540, -76.768920, '990300304', 'Automatico', '2026-10-06 08:00:00');

-- Vigencias amplias (hasta 2027-12-31) para asegurar resultados vigentes durante evaluación
INSERT INTO Horarios (id_taller, dia_semana, hora_inicio, hora_fin, fecha_inicio, fecha_fin) VALUES
(1, 'Sábado', '09:00', '11:00', '2026-10-01', '2027-12-31'),
(1, 'Miércoles', '16:00', '18:00', '2026-10-01', '2027-12-31'),
(2, 'Martes', '16:30', '18:00', '2026-10-01', '2027-12-31'),
(2, 'Jueves', '16:30', '18:00', '2026-10-01', '2027-12-31'),
(3, 'Sábado', '10:00', '12:00', '2026-10-01', '2027-12-31'),
(4, 'Sábado', '08:30', '10:00', '2026-10-01', '2027-12-31');

INSERT INTO Tarifas (id_taller, monto, modalidad_cobro, fecha_inicio, fecha_fin) VALUES
(1, 140.00, 'Mensual', '2026-10-01 00:00:00', '2027-12-31 23:59:59'),
(2, 120.00, 'Mensual', '2026-10-01 00:00:00', '2027-12-31 23:59:59'),
(3, 210.00, 'Mensual', '2026-10-01 00:00:00', '2027-12-31 23:59:59'),
(4, 180.00, 'Mensual', '2026-10-01 00:00:00', '2027-12-31 23:59:59');

-- 5 evaluaciones con fechas explícitas equivalentes a MongoDB
INSERT INTO Evaluaciones (id_padre, id_taller, calificacion, comentario, fecha_evaluacion) VALUES
(1, 1, 5, 'Excelente trato a los niños y materiales bien organizados.', '2026-10-18 15:20:00'),
(2, 1, 4, 'Buen horario los sábados, recomendable en Ate.', '2026-10-19 11:15:00'),
(1, 2, 5, 'Muy buena disciplina deportiva y seguimiento del profesor.', '2026-10-20 18:00:00'),
(3, 3, 5, 'Mi hijo aprendió lógica de programación muy rápido.', '2026-10-25 12:10:00'),
(2, 4, 3, 'Buena piscina, pero falta publicar horarios actualizados.', '2026-10-27 16:40:00');

INSERT INTO Contactos (id_padre, id_taller, fecha_hora_contacto, medio_contacto) VALUES
(1, 1, '2026-10-15 16:00:00', 'WhatsApp'),
(1, 2, '2026-10-16 17:30:00', 'WhatsApp'),
(2, 4, '2026-10-17 11:00:00', 'Llamada'),
(3, 3, '2026-10-21 20:00:00', 'WhatsApp'),
(3, 1, '2026-10-22 10:15:00', 'Correo');

-- 3 búsquedas con fechas explícitas equivalentes a MongoDB
INSERT INTO Busquedas (id_padre, id_categoria, texto_busqueda, fecha_hora_busqueda, edad_objetivo, distrito_detectado, precio_maximo) VALUES
(1, 1, 'fútbol para niño de 9 años en Ate hasta 150 soles', '2026-10-15 14:00:00', 9, 'Ate', 150.00),
(2, 1, 'natación adolescentes Chaclacayo fines de semana', '2026-10-17 10:20:00', 15, 'Chaclacayo', 200.00),
(3, 3, 'taller de robótica Santa Anita niños 10 años', '2026-10-21 19:30:00', 10, 'Santa Anita', 220.00);
GO