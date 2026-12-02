-- ============================================================================
-- Proyecto: Aura - TallerKids (1ASI0787 Base de Datos - NRC 7938 - UPC 2026-20)
-- Archivo: 04_sqlserver_trigger_indices_pruebas.sql
-- Descripción: Trigger histórico sobre Tarifas (con pruebas en registro temporal),
--              índices básicos (Preclase 11) y consulta para plan de ejecución.
-- ============================================================================

USE TallerKidsDB;
GO

-- 1. TRIGGER HISTÓRICO SOBRE TARIFAS (UPDATE y DELETE - RN-015)
CREATE OR ALTER TRIGGER dbo.trg_Auditoria_Tarifas
ON Tarifas
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO AuditoriaTarifas (
            id_tarifa, id_taller, monto_anterior, monto_nuevo,
            modalidad_anterior, modalidad_nueva, tipo_operacion
        )
        SELECT d.id_tarifa, d.id_taller, d.monto, i.monto,
               d.modalidad_cobro, i.modalidad_cobro, 'UPDATE'
        FROM deleted d
        INNER JOIN inserted i ON d.id_tarifa = i.id_tarifa
        WHERE d.monto <> i.monto OR d.modalidad_cobro <> i.modalidad_cobro;
    END
    ELSE IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        INSERT INTO AuditoriaTarifas (
            id_tarifa, id_taller, monto_anterior, monto_nuevo,
            modalidad_anterior, modalidad_nueva, tipo_operacion
        )
        SELECT d.id_tarifa, d.id_taller, d.monto, NULL,
               d.modalidad_cobro, NULL, 'DELETE'
        FROM deleted d;
    END
END;
GO

-- Pruebas del trigger usando una tarifa temporal (NO altera las 4 tarifas base):
-- 1) Inserción temporal de prueba:
INSERT INTO Tarifas (id_taller, monto, modalidad_cobro, fecha_inicio, fecha_fin)
VALUES (1, 45.00, 'Por clase', '2026-11-01 00:00:00', '2027-12-31 23:59:59');

DECLARE @id_tarifa_prueba INT = SCOPE_IDENTITY();

-- 2) Actualización de monto sobre la tarifa temporal (dispara UPDATE):
UPDATE Tarifas SET monto = 55.00 WHERE id_tarifa = @id_tarifa_prueba;

-- 3) Eliminación de la tarifa temporal (dispara DELETE sin error FK):
DELETE FROM Tarifas WHERE id_tarifa = @id_tarifa_prueba;

-- 4) Verificar registros históricos generados en AuditoriaTarifas:
SELECT * FROM AuditoriaTarifas ORDER BY id_auditoria DESC;
GO

-- 2. ÍNDICES Y COMPARACIÓN DE PLAN DE EJECUCIÓN (Preclase 11 - activar Ctrl+M en SSMS)
-- Paso 1: Ejecutar ANTES de crear el índice y capturar Plan de Ejecución Real:
SELECT id_taller, nombre, direccion, distrito
FROM Talleres
WHERE distrito = 'Ate';

SELECT id_tarifa, id_taller, monto, modalidad_cobro
FROM Tarifas
WHERE id_taller = 1 AND modalidad_cobro = 'Mensual';

-- Paso 2: Crear índices básicos justificados por consultas frecuentes (sin INCLUDE):
CREATE INDEX IX_Talleres_Distrito
ON Talleres(distrito);

CREATE INDEX IX_Tarifas_Taller_Modalidad
ON Tarifas(id_taller, modalidad_cobro);
GO

-- Paso 3: Re-ejecutar ambas consultas y capturar Plan de Ejecución Real POSTERIOR:
SELECT id_taller, nombre, direccion, distrito
FROM Talleres
WHERE distrito = 'Ate';

SELECT id_tarifa, id_taller, monto, modalidad_cobro
FROM Tarifas
WHERE id_taller = 1 AND modalidad_cobro = 'Mensual';
GO