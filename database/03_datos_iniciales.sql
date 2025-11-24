-- =============================================
-- Script: Datos Iniciales (Seed Data)
-- Descripción: Inserta datos base para iniciar el sistema
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- Insertar Roles del Sistema
-- =============================================
SET IDENTITY_INSERT Roles ON;

INSERT INTO Roles (IdRol, NombreRol, Descripcion, Activo) VALUES
(1, 'Administrador', 'Acceso completo al sistema, gestión de usuarios y configuración', 1),
(2, 'Coordinador', 'Revisa y aprueba/rechaza expedientes registrados por técnicos', 1),
(3, 'Técnico', 'Registra expedientes e indicios en el sistema', 1);

SET IDENTITY_INSERT Roles OFF;
GO

PRINT '✓ Roles insertados correctamente';
GO

-- =============================================
-- Insertar Usuario Administrador por Defecto
-- Contraseña: Admin123! (en producción debe cambiarse)
-- Hash simulado - en producción usar bcrypt o similar
-- =============================================
SET IDENTITY_INSERT Usuarios ON;

INSERT INTO Usuarios (
    IdUsuario, 
    Nombre, 
    Apellido, 
    Email, 
    Usuario, 
    Contrasena, 
    IdRol, 
    Telefono, 
    Activo
) VALUES (
    1,
    'Administrador',
    'Sistema',
    'admin@dicri.gob.mx',
    'admin',
    '$2a$10$YourHashedPasswordHere', -- Cambiar por hash real en producción
    1,
    '5555555555',
    1
);

SET IDENTITY_INSERT Usuarios OFF;
GO

PRINT '✓ Usuario administrador creado correctamente';
PRINT '  Usuario: admin';
PRINT '  Contraseña: Admin123! (CAMBIAR EN PRODUCCIÓN)';
GO

-- =============================================
-- Insertar Usuarios de Ejemplo (Opcional - solo para desarrollo)
-- =============================================
INSERT INTO Usuarios (
    Nombre, 
    Apellido, 
    Email, 
    Usuario, 
    Contrasena, 
    IdRol, 
    Telefono, 
    Activo
) VALUES 
(
    'Juan',
    'Pérez García',
    'juan.perez@dicri.gob.mx',
    'jperez',
    '$2a$10$YourHashedPasswordHere',
    2, -- Coordinador
    '5551234567',
    1
),
(
    'María',
    'López Hernández',
    'maria.lopez@dicri.gob.mx',
    'mlopez',
    '$2a$10$YourHashedPasswordHere',
    3, -- Técnico
    '5559876543',
    1
),
(
    'Carlos',
    'Ramírez Torres',
    'carlos.ramirez@dicri.gob.mx',
    'cramirez',
    '$2a$10$YourHashedPasswordHere',
    3, -- Técnico
    '5555551234',
    1
);
GO

PRINT '✓ Usuarios de ejemplo insertados correctamente';
GO

-- =============================================
-- Verificar datos insertados
-- =============================================
PRINT '';
PRINT '====================================';
PRINT 'RESUMEN DE DATOS INICIALES';
PRINT '====================================';

SELECT 'ROLES' as Tabla, COUNT(*) as Total FROM Roles;
SELECT 'USUARIOS' as Tabla, COUNT(*) as Total FROM Usuarios;

PRINT '';
PRINT 'Lista de Usuarios creados:';
SELECT 
    u.Usuario,
    u.Nombre + ' ' + u.Apellido as NombreCompleto,
    r.NombreRol as Rol,
    u.Email
FROM Usuarios u
INNER JOIN Roles r ON u.IdRol = r.IdRol
WHERE u.Activo = 1;
GO
