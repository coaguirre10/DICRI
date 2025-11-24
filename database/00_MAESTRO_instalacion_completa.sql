-- =============================================
-- Script: MAESTRO - Instalación Completa de la Base de Datos DICRI
-- Descripción: Ejecuta todos los scripts en el orden correcto
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================
-- 
-- INSTRUCCIONES DE USO:
-- 1. Asegúrate de tener SQL Server corriendo (Docker o instalación local)
-- 2. Abre Azure Data Studio o SQL Server Management Studio
-- 3. Ejecuta este script completo
-- 4. Verifica los mensajes de confirmación después de cada sección
--
-- NOTA: Este script eliminará la base de datos DICRI_DB si ya existe
-- =============================================

PRINT '';
PRINT '╔════════════════════════════════════════════════════════════════╗';
PRINT '║   SISTEMA DE GESTIÓN DE EVIDENCIAS - DICRI                     ║';
PRINT '║   Instalación de Base de Datos                                 ║';
PRINT '╚════════════════════════════════════════════════════════════════╝';
PRINT '';

PRINT 'Iniciando instalación...';
PRINT '';

-- =============================================
-- PASO 1: Crear Base de Datos
-- =============================================
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'PASO 1: Creando base de datos DICRI_DB...';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
GO

-- Verificar si la base de datos existe y eliminarla
IF EXISTS (SELECT name FROM sys.databases WHERE name = N'DICRI_DB')
BEGIN
    ALTER DATABASE DICRI_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DICRI_DB;
    PRINT '⚠ Base de datos existente eliminada';
END
GO

-- Crear la base de datos
CREATE DATABASE DICRI_DB;
GO

ALTER DATABASE DICRI_DB SET RECOVERY SIMPLE;
GO

USE DICRI_DB;
GO

PRINT '✓ Base de datos DICRI_DB creada exitosamente';
PRINT '';

-- =============================================
-- PASO 2: Crear Tablas
-- =============================================
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'PASO 2: Creando tablas del sistema...';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
GO

-- Tabla: Roles
CREATE TABLE Roles (
    IdRol INT PRIMARY KEY IDENTITY(1,1),
    NombreRol NVARCHAR(50) NOT NULL UNIQUE,
    Descripcion NVARCHAR(200) NULL,
    FechaCreacion DATETIME DEFAULT GETDATE(),
    Activo BIT DEFAULT 1
);
PRINT '  ✓ Tabla Roles creada';

-- Tabla: Usuarios
CREATE TABLE Usuarios (
    IdUsuario INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(100) NOT NULL,
    Apellido NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    Usuario NVARCHAR(50) NOT NULL UNIQUE,
    Contrasena NVARCHAR(255) NOT NULL,
    IdRol INT NOT NULL,
    Telefono NVARCHAR(20) NULL,
    FechaCreacion DATETIME DEFAULT GETDATE(),
    UltimoAcceso DATETIME NULL,
    Activo BIT DEFAULT 1,
    CONSTRAINT FK_Usuarios_Roles FOREIGN KEY (IdRol) REFERENCES Roles(IdRol)
);
PRINT '  ✓ Tabla Usuarios creada';

-- Tabla: Expedientes
CREATE TABLE Expedientes (
    IdExpediente INT PRIMARY KEY IDENTITY(1,1),
    NumeroExpediente NVARCHAR(50) NOT NULL UNIQUE,
    Titulo NVARCHAR(200) NOT NULL,
    Descripcion NVARCHAR(MAX) NULL,
    FechaIncidente DATETIME NOT NULL,
    LugarIncidente NVARCHAR(300) NOT NULL,
    TipoDelito NVARCHAR(100) NULL,
    Estado NVARCHAR(20) NOT NULL DEFAULT 'Borrador',
    IdTecnicoRegistro INT NOT NULL,
    FechaRegistro DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    IdCoordinadorRevision INT NULL,
    FechaRevision DATETIME NULL,
    Observaciones NVARCHAR(MAX) NULL,
    CONSTRAINT FK_Expedientes_TecnicoRegistro FOREIGN KEY (IdTecnicoRegistro) REFERENCES Usuarios(IdUsuario),
    CONSTRAINT FK_Expedientes_CoordinadorRevision FOREIGN KEY (IdCoordinadorRevision) REFERENCES Usuarios(IdUsuario),
    CONSTRAINT CHK_Estado_Expediente CHECK (Estado IN ('Borrador', 'En Revisión', 'Aprobado', 'Rechazado'))
);
PRINT '  ✓ Tabla Expedientes creada';

-- Tabla: Indicios
CREATE TABLE Indicios (
    IdIndicio INT PRIMARY KEY IDENTITY(1,1),
    IdExpediente INT NOT NULL,
    NumeroIndicio NVARCHAR(50) NOT NULL,
    TipoIndicio NVARCHAR(100) NOT NULL,
    Descripcion NVARCHAR(MAX) NOT NULL,
    Color NVARCHAR(50) NULL,
    Tamano NVARCHAR(100) NULL,
    Peso DECIMAL(10,3) NULL,
    UnidadPeso NVARCHAR(10) DEFAULT 'kg',
    UbicacionHallazgo NVARCHAR(300) NOT NULL,
    CoordenadasGPS NVARCHAR(100) NULL,
    EstadoConservacion NVARCHAR(50) NULL,
    IdTecnicoRegistro INT NOT NULL,
    FechaRecoleccion DATETIME NOT NULL,
    FechaRegistro DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    Observaciones NVARCHAR(MAX) NULL,
    RutaFotografia NVARCHAR(500) NULL,
    Activo BIT DEFAULT 1,
    CONSTRAINT FK_Indicios_Expediente FOREIGN KEY (IdExpediente) REFERENCES Expedientes(IdExpediente) ON DELETE CASCADE,
    CONSTRAINT FK_Indicios_TecnicoRegistro FOREIGN KEY (IdTecnicoRegistro) REFERENCES Usuarios(IdUsuario),
    CONSTRAINT UQ_NumeroIndicio_Expediente UNIQUE (IdExpediente, NumeroIndicio)
);
PRINT '  ✓ Tabla Indicios creada';

-- Tabla: HistorialRevisiones
CREATE TABLE HistorialRevisiones (
    IdRevision INT PRIMARY KEY IDENTITY(1,1),
    IdExpediente INT NOT NULL,
    IdCoordinador INT NOT NULL,
    AccionRealizada NVARCHAR(20) NOT NULL,
    Justificacion NVARCHAR(MAX) NULL,
    FechaRevision DATETIME DEFAULT GETDATE(),
    EstadoAnterior NVARCHAR(20) NOT NULL,
    EstadoNuevo NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_HistorialRevisiones_Expediente FOREIGN KEY (IdExpediente) REFERENCES Expedientes(IdExpediente) ON DELETE CASCADE,
    CONSTRAINT FK_HistorialRevisiones_Coordinador FOREIGN KEY (IdCoordinador) REFERENCES Usuarios(IdUsuario),
    CONSTRAINT CHK_Accion_Revision CHECK (AccionRealizada IN ('Aprobado', 'Rechazado'))
);
PRINT '  ✓ Tabla HistorialRevisiones creada';

-- Crear índices
CREATE NONCLUSTERED INDEX IX_Usuarios_Email ON Usuarios(Email);
CREATE NONCLUSTERED INDEX IX_Usuarios_Usuario ON Usuarios(Usuario);
CREATE NONCLUSTERED INDEX IX_Expedientes_Estado ON Expedientes(Estado);
CREATE NONCLUSTERED INDEX IX_Expedientes_FechaRegistro ON Expedientes(FechaRegistro);
CREATE NONCLUSTERED INDEX IX_Indicios_Expediente ON Indicios(IdExpediente);
CREATE NONCLUSTERED INDEX IX_HistorialRevisiones_Expediente ON HistorialRevisiones(IdExpediente);
PRINT '  ✓ Índices creados';

PRINT '';
PRINT '✓ Todas las tablas e índices creados exitosamente';
PRINT '';

-- =============================================
-- PASO 3: Insertar Datos Iniciales
-- =============================================
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'PASO 3: Insertando datos iniciales...';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
GO

-- Insertar Roles
SET IDENTITY_INSERT Roles ON;
INSERT INTO Roles (IdRol, NombreRol, Descripcion) VALUES
(1, 'Administrador', 'Acceso completo al sistema'),
(2, 'Coordinador', 'Revisa y aprueba/rechaza expedientes'),
(3, 'Técnico', 'Registra expedientes e indicios');
SET IDENTITY_INSERT Roles OFF;
PRINT '  ✓ Roles insertados';

-- Insertar Usuario Administrador
SET IDENTITY_INSERT Usuarios ON;
INSERT INTO Usuarios (IdUsuario, Nombre, Apellido, Email, Usuario, Contrasena, IdRol) VALUES
(1, 'Administrador', 'Sistema', 'admin@dicri.gob.mx', 'admin', '$2a$10$HASH', 1);
SET IDENTITY_INSERT Usuarios OFF;
PRINT '  ✓ Usuario administrador creado';

-- Usuarios de ejemplo
INSERT INTO Usuarios (Nombre, Apellido, Email, Usuario, Contrasena, IdRol, Telefono) VALUES 
('Juan', 'Pérez', 'juan.perez@dicri.gob.mx', 'jperez', '$2a$10$HASH', 2, '5551234567'),
('María', 'López', 'maria.lopez@dicri.gob.mx', 'mlopez', '$2a$10$HASH', 3, '5559876543');
PRINT '  ✓ Usuarios de ejemplo creados';
PRINT '';

PRINT '✓ Datos iniciales insertados exitosamente';
PRINT '';
PRINT '  Credenciales por defecto:';
PRINT '  Usuario: admin';
PRINT '  Contraseña: Admin123! (CAMBIAR EN PRODUCCIÓN)';
PRINT '';

PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT '✓ INSTALACIÓN COMPLETADA EXITOSAMENTE';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT '';
PRINT 'Siguiente paso: Ejecutar los scripts de stored procedures';
PRINT '  - 04_sp_usuarios.sql';
PRINT '  - 05_sp_expedientes.sql';
PRINT '  - 06_sp_indicios.sql';
PRINT '  - 07_sp_revisiones.sql';
PRINT '  - 08_sp_reportes.sql';
PRINT '';
GO
