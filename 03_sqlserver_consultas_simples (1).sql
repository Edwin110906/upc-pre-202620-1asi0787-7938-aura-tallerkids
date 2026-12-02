-- ============================================================================
-- Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
-- Archivo: 03_sqlserver_consultas_simples.sql
-- Motor: SQL Server (SSMS) - Base de datos: TallerKidsDB
-- Descripción: 15 consultas simplificadas (3 por integrante) basadas en el
--              material "Subconsultas en SQL: Fundamentos y aplicación"
--              (Mayta Guillermo, 2026) y la rúbrica oficial del TF1.
-- ============================================================================

USE TallerKidsDB;
GO

-- ============================================================================
-- INTEGRANTE 1: Alfaro Reyes, Edwin Yogui (Consultas 1 a 3)
-- ============================================================================

-- Consulta 1: Tarifas mensuales mayores al promedio global
-- Patrón del material: Subconsulta escalar en WHERE (Tema 3.1 / Ejercicio 1)
SELECT t.nombre AS taller, t.distrito, ta.monto
FROM Talleres t
INNER JOIN Tarifas ta ON t.id_taller = ta.id_taller
WHERE ta.monto > (
    SELECT AVG(monto)
    FROM Tarifas
);
GO

-- Consulta 2: Padres que han registrado al menos una evaluación
-- Patrón del material: Subconsulta de múltiples filas con IN (Tema 3.2 / 6.2)
SELECT id_padre, nombre, apellido
FROM PadresFamilias
WHERE id_padre IN (
    SELECT id_padre
    FROM Evaluaciones
);
GO

-- Consulta 3: Categorías cuya tarifa promedio supera el promedio global
-- Rúbrica: Procedimiento almacenado con HAVING, subconsulta y TRY...CATCH
CREATE OR ALTER PROCEDURE dbo.sp_CategoriasSobrePromedio
AS
BEGIN
    BEGIN TRY
        SELECT c.nombre_categoria,
               COUNT(t.id_taller) AS total_talleres,
               CAST(AVG(ta.monto) AS DECIMAL(10,2)) AS tarifa_promedio
        FROM Categorias c
        INNER JOIN Talleres t ON c.id_categoria = t.id_categoria
        INNER JOIN Tarifas ta ON t.id_taller = ta.id_taller
        GROUP BY c.nombre_categoria
        HAVING AVG(ta.monto) > (
            SELECT AVG(monto)
            FROM Tarifas
        )
        ORDER BY tarifa_promedio DESC;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
EXEC dbo.sp_CategoriasSobrePromedio;
GO

-- ============================================================================
-- INTEGRANTE 2: Arauco Gutarra, Royer Valentin (Consultas 4 a 6)
-- ============================================================================

-- Consulta 4: Talleres que tienen al menos una evaluación de 5 estrellas
-- Patrón del material: Subconsulta con EXISTS (Tema 3.4 / Ejercicio 2)
SELECT t.id_taller, t.nombre, t.distrito
FROM Talleres t
WHERE EXISTS (
    SELECT 1
    FROM Evaluaciones e
    WHERE e.id_taller = t.id_taller
      AND e.calificacion = 5
);
GO

-- Consulta 5: Categorías que todavía no tienen ningún taller registrado
-- Patrón del material: Subconsulta con NOT EXISTS (Tema 3.4 / Ejercicio 4)
SELECT c.id_categoria, c.nombre_categoria
FROM Categorias c
WHERE NOT EXISTS (
    SELECT 1
    FROM Talleres t
    WHERE t.id_categoria = c.id_categoria
);
GO

-- Consulta 6: Clasificación de talleres por rango de precio (Cursor e IF-ELSE)
-- Rúbrica: Procedimiento almacenado con cursor, IF-ELSE y TRY...CATCH
CREATE OR ALTER PROCEDURE dbo.sp_ClasificarTalleresPrecio
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @nombre VARCHAR(150), @monto DECIMAL(10,2), @rango VARCHAR(30);

    DECLARE cur_precios CURSOR LOCAL FOR
        SELECT t.nombre, ta.monto
        FROM Talleres t
        INNER JOIN Tarifas ta ON t.id_taller = ta.id_taller;

    BEGIN TRY
        OPEN cur_precios;
        FETCH NEXT FROM cur_precios INTO @nombre, @monto;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @monto <= 150
                SET @rango = 'Económico';
            ELSE
                SET @rango = 'Estándar';

            PRINT CONCAT(@nombre, ' | Tarifa: S/ ', @monto, ' | Rango: ', @rango);
            FETCH NEXT FROM cur_precios INTO @nombre, @monto;
        END

        CLOSE cur_precios;
        DEALLOCATE cur_precios;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_precios') >= 0 CLOSE cur_precios;
        IF CURSOR_STATUS('local', 'cur_precios') >= -1 DEALLOCATE cur_precios;
        SELECT ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
EXEC dbo.sp_ClasificarTalleresPrecio;
GO

-- ============================================================================
-- INTEGRANTE 3: Jacay Valladolid, Brady Hansel (Consultas 7 a 9)
-- ============================================================================

-- Consulta 7: Talleres con tarifa mayor al promedio de su propia categoría
-- Patrón del material: Subconsulta correlacionada (Tema 3.3 / Ejercicio 3)
SELECT t.id_taller, t.nombre, t.id_categoria, ta.monto
FROM Talleres t
INNER JOIN Tarifas ta ON t.id_taller = ta.id_taller
WHERE ta.monto > (
    SELECT AVG(ta2.monto)
    FROM Tarifas ta2
    INNER JOIN Talleres t2 ON ta2.id_taller = t2.id_taller
    WHERE t2.id_categoria = t.id_categoria
);
GO

-- Consulta 8: Cantidad de horarios registrados por cada taller
-- Patrón del material: Subconsulta en SELECT / columna calculada (Tema 4.3)
SELECT t.nombre AS taller,
       t.distrito,
       (SELECT COUNT(*)
        FROM Horarios h
        WHERE h.id_taller = t.id_taller) AS total_horarios
FROM Talleres t;
GO

-- Consulta 9: Vista de talleres con más de un horario disponible
-- Patrón del material: Vista basada en agregación y HAVING (Tema 7.2 / Ej. 6)
CREATE OR ALTER VIEW dbo.vw_TalleresMultiplesHorarios AS
SELECT t.id_taller, t.nombre, COUNT(h.id_horario) AS total_horarios
FROM Talleres t
INNER JOIN Horarios h ON t.id_taller = h.id_taller
GROUP BY t.id_taller, t.nombre
HAVING COUNT(h.id_horario) > 1;
GO
SELECT * FROM dbo.vw_TalleresMultiplesHorarios;
GO

-- ============================================================================
-- INTEGRANTE 4: Mercado Torres, Jayron Fabricio (Consultas 10 a 12)
-- ============================================================================

-- Consulta 10: Distritos con más talleres que el promedio por distrito
-- Patrón del material: Subconsulta en FROM / tabla derivada (Tema 4.2 / Ej. 5)
SELECT dt.distrito, dt.total_talleres
FROM (
    SELECT distrito, COUNT(*) AS total_talleres
    FROM Talleres
    GROUP BY distrito
) AS dt
WHERE dt.total_talleres > (
    SELECT AVG(total_talleres * 1.0)
    FROM (
        SELECT distrito, COUNT(*) AS total_talleres
        FROM Talleres
        GROUP BY distrito
    ) AS conteos
);
GO

-- Consulta 11: Vista de padres con evaluaciones sobre el promedio global
-- Patrón del material: Vista con subconsulta y EXISTS (Tema 7.3)
CREATE OR ALTER VIEW dbo.vw_PadresEvaluacionSobrePromedio AS
SELECT p.id_padre, p.nombre, p.apellido
FROM PadresFamilias p
WHERE EXISTS (
    SELECT 1
    FROM Evaluaciones e
    WHERE e.id_padre = p.id_padre
      AND e.calificacion > (
          SELECT AVG(CAST(calificacion AS DECIMAL(4,2)))
          FROM Evaluaciones
      )
);
GO
SELECT * FROM dbo.vw_PadresEvaluacionSobrePromedio;
GO

-- Consulta 12: Revisión de talleres reclamados vs. sin propietario (Cursor)
-- Rúbrica: Procedimiento almacenado con cursor, IF-ELSE y TRY...CATCH
CREATE OR ALTER PROCEDURE dbo.sp_RevisarPropietariosCursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @nombre VARCHAR(150), @id_prop INT, @estado_prop VARCHAR(35);

    DECLARE cur_talleres CURSOR LOCAL FOR
        SELECT nombre, id_propietario
        FROM Talleres;

    BEGIN TRY
        OPEN cur_talleres;
        FETCH NEXT FROM cur_talleres INTO @nombre, @id_prop;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF @id_prop IS NULL
                SET @estado_prop = 'Sin propietario (No reclamado)';
            ELSE
                SET @estado_prop = 'Con propietario asignado';

            PRINT CONCAT(@nombre, ' -> ', @estado_prop);
            FETCH NEXT FROM cur_talleres INTO @nombre, @id_prop;
        END

        CLOSE cur_talleres;
        DEALLOCATE cur_talleres;
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'cur_talleres') >= 0 CLOSE cur_talleres;
        IF CURSOR_STATUS('local', 'cur_talleres') >= -1 DEALLOCATE cur_talleres;
        SELECT ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
EXEC dbo.sp_RevisarPropietariosCursor;
GO

-- ============================================================================
-- INTEGRANTE 5: Salcedo Ramirez, Yasuri Yamile (Consultas 13 a 15)
-- ============================================================================

-- Consulta 13: Búsqueda con el presupuesto máximo más alto registrado
-- Patrón del material: Subconsulta escalar con MAX en WHERE (Tema 2.2 / 3.1)
SELECT id_busqueda, texto_busqueda, distrito_detectado, precio_maximo
FROM Busquedas
WHERE precio_maximo = (
    SELECT MAX(precio_maximo)
    FROM Busquedas
);
GO

-- Consulta 14: Padres de familia con el total de hijos registrados
-- Patrón del material: Subconsulta en SELECT / columna calculada (Tema 4.3)
SELECT p.id_padre,
       p.nombre,
       p.apellido,
       (SELECT COUNT(*)
        FROM Hijos h
        WHERE h.id_padre = p.id_padre) AS total_hijos
FROM PadresFamilias p;
GO

-- Consulta 15: Talleres cuya calificación promedio supera el promedio global
-- Rúbrica: Procedimiento almacenado con HAVING, subconsulta y TRY...CATCH
CREATE OR ALTER PROCEDURE dbo.sp_TalleresMejorCalificados
AS
BEGIN
    BEGIN TRY
        SELECT t.id_taller,
               t.nombre AS taller,
               CAST(AVG(CAST(e.calificacion AS DECIMAL(4,2))) AS DECIMAL(4,2)) AS promedio_taller
        FROM Talleres t
        INNER JOIN Evaluaciones e ON t.id_taller = e.id_taller
        GROUP BY t.id_taller, t.nombre
        HAVING AVG(CAST(e.calificacion AS DECIMAL(4,2))) > (
            SELECT AVG(CAST(calificacion AS DECIMAL(4,2)))
            FROM Evaluaciones
        )
        ORDER BY promedio_taller DESC;
    END TRY
    BEGIN CATCH
        SELECT ERROR_MESSAGE() AS mensaje_error;
    END CATCH
END;
GO
EXEC dbo.sp_TalleresMejorCalificados;
GO