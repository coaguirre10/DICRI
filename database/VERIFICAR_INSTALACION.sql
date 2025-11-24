-- =============================================
-- Script: Verificación de Instalación DICRI
-- Descripción: Verifica que todas las tablas y procedimientos estén creados
-- =============================================

-- Verificar base de datos actual
SELECT DB_NAME() as BaseDatosActual;
GO

-- Cambiar a DICRI_DB
USE DICRI_DB;
GO

PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'VERIFICACIÓN DE INSTALACIÓN - BASE DE DATOS DICRI';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT '';
GO

-- Verificar tablas
PRINT 'TABLAS INSTALADAS:';
SELECT 
    TABLE_NAME as Tabla,
    'OK' as Estado
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
GO

PRINT '';
GO

-- Verificar procedimientos almacenados
PRINT 'PROCEDIMIENTOS ALMACENADOS:';
SELECT 
    ROUTINE_NAME as Procedimiento,
    'OK' as Estado
FROM INFORMATION_SCHEMA.ROUTINES
WHERE ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;
GO

PRINT '';
GO

-- Verificar datos iniciales
PRINT 'DATOS INICIALES:';
SELECT 'Roles' as Tabla, COUNT(*) as Registros FROM Roles
UNION ALL
SELECT 'Usuarios', COUNT(*) FROM Usuarios
UNION ALL
SELECT 'Expedientes', COUNT(*) FROM Expedientes
UNION ALL
SELECT 'Indicios', COUNT(*) FROM Indicios
UNION ALL
SELECT 'Revisiones', COUNT(*) FROM HistorialRevisiones;
GO

PRINT '';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'Si ves 5 tablas y 26+ procedimientos, ¡la instalación fue exitosa!';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
GO
