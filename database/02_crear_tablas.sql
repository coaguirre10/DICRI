-- =============================================
-- Script: Crear Tablas del Sistema DICRI
-- Descripción: Define todas las tablas principales del sistema
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- TABLA: Roles
-- Descripción: Define los roles de usuario en el sistema
-- =============================================
CREATE TABLE Roles (
    IdRol INT PRIMARY KEY IDENTITY(1,1),
    NombreRol NVARCHAR(50) NOT NULL UNIQUE,
    Descripcion NVARCHAR(200) NULL,
    FechaCreacion DATETIME DEFAULT GETDATE(),
    Activo BIT DEFAULT 1
);
GO

-- =============================================
-- TABLA: Usuarios
-- Descripción: Almacena información del personal de DICRI
-- =============================================
CREATE TABLE Usuarios (
    IdUsuario INT PRIMARY KEY IDENTITY(1,1),
    Nombre NVARCHAR(100) NOT NULL,
    Apellido NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    Usuario NVARCHAR(50) NOT NULL UNIQUE,
    Contrasena NVARCHAR(255) NOT NULL, -- Se almacenará hash
    IdRol INT NOT NULL,
    Telefono NVARCHAR(20) NULL,
    FechaCreacion DATETIME DEFAULT GETDATE(),
    UltimoAcceso DATETIME NULL,
    Activo BIT DEFAULT 1,
    
    CONSTRAINT FK_Usuarios_Roles FOREIGN KEY (IdRol) 
        REFERENCES Roles(IdRol)
);
GO

-- =============================================
-- TABLA: Expedientes
-- Descripción: Registros de expedientes DICRI
-- Estados: Borrador, En Revisión, Aprobado, Rechazado
-- =============================================
CREATE TABLE Expedientes (
    IdExpediente INT PRIMARY KEY IDENTITY(1,1),
    NumeroExpediente NVARCHAR(50) NOT NULL UNIQUE,
    Titulo NVARCHAR(200) NOT NULL,
    Descripcion NVARCHAR(MAX) NULL,
    FechaIncidente DATETIME NOT NULL,
    LugarIncidente NVARCHAR(300) NOT NULL,
    TipoDelito NVARCHAR(100) NULL,
    Estado NVARCHAR(20) NOT NULL DEFAULT 'Borrador', -- Borrador, En Revisión, Aprobado, Rechazado
    IdTecnicoRegistro INT NOT NULL, -- Usuario que registra
    FechaRegistro DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    IdCoordinadorRevision INT NULL, -- Usuario coordinador que revisa
    FechaRevision DATETIME NULL,
    Observaciones NVARCHAR(MAX) NULL,
    
    CONSTRAINT FK_Expedientes_TecnicoRegistro FOREIGN KEY (IdTecnicoRegistro) 
        REFERENCES Usuarios(IdUsuario),
    CONSTRAINT FK_Expedientes_CoordinadorRevision FOREIGN KEY (IdCoordinadorRevision) 
        REFERENCES Usuarios(IdUsuario),
    CONSTRAINT CHK_Estado_Expediente CHECK (Estado IN ('Borrador', 'En Revisión', 'Aprobado', 'Rechazado'))
);
GO

-- =============================================
-- TABLA: Indicios
-- Descripción: Evidencias/objetos recolectados en cada expediente
-- =============================================
CREATE TABLE Indicios (
    IdIndicio INT PRIMARY KEY IDENTITY(1,1),
    IdExpediente INT NOT NULL,
    NumeroIndicio NVARCHAR(50) NOT NULL, -- Número de indicio dentro del expediente
    TipoIndicio NVARCHAR(100) NOT NULL, -- Ej: Arma, Huella, Documento, Biológico, etc.
    Descripcion NVARCHAR(MAX) NOT NULL,
    Color NVARCHAR(50) NULL,
    Tamano NVARCHAR(100) NULL, -- Dimensiones del objeto
    Peso DECIMAL(10,3) NULL, -- En kilogramos
    UnidadPeso NVARCHAR(10) DEFAULT 'kg',
    UbicacionHallazgo NVARCHAR(300) NOT NULL, -- Dónde fue encontrado
    CoordenadasGPS NVARCHAR(100) NULL, -- Opcional: lat,long
    EstadoConservacion NVARCHAR(50) NULL, -- Bueno, Regular, Malo, Deteriorado
    IdTecnicoRegistro INT NOT NULL, -- Técnico que registra el indicio
    FechaRecoleccion DATETIME NOT NULL,
    FechaRegistro DATETIME DEFAULT GETDATE(),
    FechaModificacion DATETIME NULL,
    Observaciones NVARCHAR(MAX) NULL,
    RutaFotografia NVARCHAR(500) NULL, -- Ruta de imagen del indicio
    Activo BIT DEFAULT 1,
    
    CONSTRAINT FK_Indicios_Expediente FOREIGN KEY (IdExpediente) 
        REFERENCES Expedientes(IdExpediente) ON DELETE CASCADE,
    CONSTRAINT FK_Indicios_TecnicoRegistro FOREIGN KEY (IdTecnicoRegistro) 
        REFERENCES Usuarios(IdUsuario),
    CONSTRAINT UQ_NumeroIndicio_Expediente UNIQUE (IdExpediente, NumeroIndicio)
);
GO

-- =============================================
-- TABLA: HistorialRevisiones
-- Descripción: Registro de todas las aprobaciones/rechazos de expedientes
-- =============================================
CREATE TABLE HistorialRevisiones (
    IdRevision INT PRIMARY KEY IDENTITY(1,1),
    IdExpediente INT NOT NULL,
    IdCoordinador INT NOT NULL, -- Usuario coordinador que realiza la revisión
    AccionRealizada NVARCHAR(20) NOT NULL, -- Aprobado, Rechazado
    Justificacion NVARCHAR(MAX) NULL, -- Requerida para rechazos
    FechaRevision DATETIME DEFAULT GETDATE(),
    EstadoAnterior NVARCHAR(20) NOT NULL,
    EstadoNuevo NVARCHAR(20) NOT NULL,
    
    CONSTRAINT FK_HistorialRevisiones_Expediente FOREIGN KEY (IdExpediente) 
        REFERENCES Expedientes(IdExpediente) ON DELETE CASCADE,
    CONSTRAINT FK_HistorialRevisiones_Coordinador FOREIGN KEY (IdCoordinador) 
        REFERENCES Usuarios(IdUsuario),
    CONSTRAINT CHK_Accion_Revision CHECK (AccionRealizada IN ('Aprobado', 'Rechazado'))
);
GO

-- =============================================
-- ÍNDICES para mejorar el rendimiento
-- =============================================

-- Índices en Usuarios
CREATE NONCLUSTERED INDEX IX_Usuarios_Email ON Usuarios(Email);
CREATE NONCLUSTERED INDEX IX_Usuarios_Usuario ON Usuarios(Usuario);
CREATE NONCLUSTERED INDEX IX_Usuarios_Rol ON Usuarios(IdRol);
GO

-- Índices en Expedientes
CREATE NONCLUSTERED INDEX IX_Expedientes_NumeroExpediente ON Expedientes(NumeroExpediente);
CREATE NONCLUSTERED INDEX IX_Expedientes_Estado ON Expedientes(Estado);
CREATE NONCLUSTERED INDEX IX_Expedientes_FechaRegistro ON Expedientes(FechaRegistro);
CREATE NONCLUSTERED INDEX IX_Expedientes_TecnicoRegistro ON Expedientes(IdTecnicoRegistro);
CREATE NONCLUSTERED INDEX IX_Expedientes_FechaIncidente ON Expedientes(FechaIncidente);
GO

-- Índices en Indicios
CREATE NONCLUSTERED INDEX IX_Indicios_Expediente ON Indicios(IdExpediente);
CREATE NONCLUSTERED INDEX IX_Indicios_TipoIndicio ON Indicios(TipoIndicio);
CREATE NONCLUSTERED INDEX IX_Indicios_FechaRecoleccion ON Indicios(FechaRecoleccion);
GO

-- Índices en HistorialRevisiones
CREATE NONCLUSTERED INDEX IX_HistorialRevisiones_Expediente ON HistorialRevisiones(IdExpediente);
CREATE NONCLUSTERED INDEX IX_HistorialRevisiones_Coordinador ON HistorialRevisiones(IdCoordinador);
CREATE NONCLUSTERED INDEX IX_HistorialRevisiones_FechaRevision ON HistorialRevisiones(FechaRevision);
GO

PRINT '✓ Tablas e índices creados exitosamente';
GO
