-- =============================================
-- Script: Crear Base de Datos DICRI
-- Descripción: Crea la base de datos principal del sistema DICRI
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

-- Verificar si la base de datos existe y eliminarla (solo para desarrollo)
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'DICRI_DB')
BEGIN
    ALTER DATABASE DICRI_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DICRI_DB;
END
GO

-- Crear la base de datos
CREATE DATABASE DICRI_DB
ON PRIMARY 
(
    NAME = N'DICRI_DB_Data',
    FILENAME = N'/var/opt/mssql/data/DICRI_DB.mdf',
    SIZE = 100MB,
    MAXSIZE = UNLIMITED,
    FILEGROWTH = 10MB
)
LOG ON 
(
    NAME = N'DICRI_DB_Log',
    FILENAME = N'/var/opt/mssql/data/DICRI_DB_log.ldf',
    SIZE = 50MB,
    MAXSIZE = 500MB,
    FILEGROWTH = 5MB
);
GO

-- Establecer opciones de la base de datos
ALTER DATABASE DICRI_DB SET RECOVERY SIMPLE;
ALTER DATABASE DICRI_DB SET AUTO_SHRINK OFF;
ALTER DATABASE DICRI_DB SET AUTO_UPDATE_STATISTICS ON;
GO

-- Usar la base de datos
USE DICRI_DB;
GO

PRINT '✓ Base de datos DICRI_DB creada exitosamente';
GO
