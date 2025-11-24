-- =============================================
-- Script: Stored Procedures para USUARIOS
-- Descripción: Procedimientos almacenados CRUD para la tabla Usuarios
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- SP: Insertar Usuario
-- Descripción: Registra un nuevo usuario en el sistema
-- =============================================
CREATE OR ALTER PROCEDURE sp_InsertarUsuario
    @Nombre NVARCHAR(100),
    @Apellido NVARCHAR(100),
    @Email NVARCHAR(150),
    @Usuario NVARCHAR(50),
    @Contrasena NVARCHAR(255), -- Hash de la contraseña
    @IdRol INT,
    @Telefono NVARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validar que el rol existe
        IF NOT EXISTS (SELECT 1 FROM Roles WHERE IdRol = @IdRol AND Activo = 1)
        BEGIN
            RAISERROR('El rol especificado no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Validar que el email no esté duplicado
        IF EXISTS (SELECT 1 FROM Usuarios WHERE Email = @Email)
        BEGIN
            RAISERROR('El email ya está registrado en el sistema', 16, 1);
            RETURN;
        END
        
        -- Validar que el usuario no esté duplicado
        IF EXISTS (SELECT 1 FROM Usuarios WHERE Usuario = @Usuario)
        BEGIN
            RAISERROR('El nombre de usuario ya está registrado', 16, 1);
            RETURN;
        END
        
        -- Insertar el usuario
        INSERT INTO Usuarios (Nombre, Apellido, Email, Usuario, Contrasena, IdRol, Telefono)
        VALUES (@Nombre, @Apellido, @Email, @Usuario, @Contrasena, @IdRol, @Telefono);
        
        -- Retornar el ID del usuario creado
        SELECT SCOPE_IDENTITY() AS IdUsuario;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

-- =============================================
-- SP: Actualizar Usuario
-- Descripción: Actualiza los datos de un usuario existente
-- =============================================
CREATE OR ALTER PROCEDURE sp_ActualizarUsuario
    @IdUsuario INT,
    @Nombre NVARCHAR(100),
    @Apellido NVARCHAR(100),
    @Email NVARCHAR(150),
    @IdRol INT,
    @Telefono NVARCHAR(20) = NULL,
    @Activo BIT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validar que el usuario existe
        IF NOT EXISTS (SELECT 1 FROM Usuarios WHERE IdUsuario = @IdUsuario)
        BEGIN
            RAISERROR('El usuario no existe', 16, 1);
            RETURN;
        END
        
        -- Validar que el rol existe
        IF NOT EXISTS (SELECT 1 FROM Roles WHERE IdRol = @IdRol AND Activo = 1)
        BEGIN
            RAISERROR('El rol especificado no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Validar que el email no esté duplicado en otro usuario
        IF EXISTS (SELECT 1 FROM Usuarios WHERE Email = @Email AND IdUsuario <> @IdUsuario)
        BEGIN
            RAISERROR('El email ya está registrado por otro usuario', 16, 1);
            RETURN;
        END
        
        -- Actualizar el usuario
        UPDATE Usuarios
        SET Nombre = @Nombre,
            Apellido = @Apellido,
            Email = @Email,
            IdRol = @IdRol,
            Telefono = @Telefono,
            Activo = @Activo
        WHERE IdUsuario = @IdUsuario;
        
        SELECT @IdUsuario AS IdUsuario;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

-- =============================================
-- SP: Cambiar Contraseña de Usuario
-- Descripción: Actualiza la contraseña de un usuario
-- =============================================
CREATE OR ALTER PROCEDURE sp_CambiarContrasenaUsuario
    @IdUsuario INT,
    @ContrasenaActual NVARCHAR(255), -- Hash de la contraseña actual
    @ContrasenaNueva NVARCHAR(255)  -- Hash de la nueva contraseña
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validar que el usuario existe y la contraseña actual es correcta
        IF NOT EXISTS (SELECT 1 FROM Usuarios WHERE IdUsuario = @IdUsuario AND Contrasena = @ContrasenaActual)
        BEGIN
            RAISERROR('Usuario no encontrado o contraseña actual incorrecta', 16, 1);
            RETURN;
        END
        
        -- Actualizar la contraseña
        UPDATE Usuarios
        SET Contrasena = @ContrasenaNueva
        WHERE IdUsuario = @IdUsuario;
        
        SELECT 1 AS Exito;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

-- =============================================
-- SP: Consultar Usuarios
-- Descripción: Obtiene la lista de usuarios con filtros opcionales
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarUsuarios
    @IdUsuario INT = NULL,
    @IdRol INT = NULL,
    @Activo BIT = NULL,
    @BusquedaTexto NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        u.IdUsuario,
        u.Nombre,
        u.Apellido,
        u.Nombre + ' ' + u.Apellido AS NombreCompleto,
        u.Email,
        u.Usuario,
        u.Telefono,
        u.IdRol,
        r.NombreRol,
        r.Descripcion AS DescripcionRol,
        u.FechaCreacion,
        u.UltimoAcceso,
        u.Activo
    FROM Usuarios u
    INNER JOIN Roles r ON u.IdRol = r.IdRol
    WHERE 
        (@IdUsuario IS NULL OR u.IdUsuario = @IdUsuario)
        AND (@IdRol IS NULL OR u.IdRol = @IdRol)
        AND (@Activo IS NULL OR u.Activo = @Activo)
        AND (
            @BusquedaTexto IS NULL 
            OR u.Nombre LIKE '%' + @BusquedaTexto + '%'
            OR u.Apellido LIKE '%' + @BusquedaTexto + '%'
            OR u.Email LIKE '%' + @BusquedaTexto + '%'
            OR u.Usuario LIKE '%' + @BusquedaTexto + '%'
        )
    ORDER BY u.Apellido, u.Nombre;
END
GO

-- =============================================
-- SP: Autenticar Usuario
-- Descripción: Valida las credenciales de un usuario para login
-- =============================================
CREATE OR ALTER PROCEDURE sp_AutenticarUsuario
    @Usuario NVARCHAR(50),
    @Contrasena NVARCHAR(255) -- Hash de la contraseña
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @IdUsuario INT;
    
    -- Buscar el usuario con las credenciales proporcionadas
    SELECT @IdUsuario = IdUsuario
    FROM Usuarios
    WHERE Usuario = @Usuario 
      AND Contrasena = @Contrasena 
      AND Activo = 1;
    
    -- Si el usuario existe, actualizar último acceso y retornar datos
    IF @IdUsuario IS NOT NULL
    BEGIN
        UPDATE Usuarios
        SET UltimoAcceso = GETDATE()
        WHERE IdUsuario = @IdUsuario;
        
        SELECT 
            u.IdUsuario,
            u.Nombre,
            u.Apellido,
            u.Nombre + ' ' + u.Apellido AS NombreCompleto,
            u.Email,
            u.Usuario,
            u.Telefono,
            u.IdRol,
            r.NombreRol,
            r.Descripcion AS DescripcionRol,
            u.FechaCreacion,
            u.UltimoAcceso,
            1 AS Autenticado
        FROM Usuarios u
        INNER JOIN Roles r ON u.IdRol = r.IdRol
        WHERE u.IdUsuario = @IdUsuario;
    END
    ELSE
    BEGIN
        -- Retornar registro vacío indicando fallo de autenticación
        SELECT 
            NULL AS IdUsuario,
            NULL AS Nombre,
            NULL AS Apellido,
            NULL AS NombreCompleto,
            NULL AS Email,
            NULL AS Usuario,
            NULL AS Telefono,
            NULL AS IdRol,
            NULL AS NombreRol,
            NULL AS DescripcionRol,
            NULL AS FechaCreacion,
            NULL AS UltimoAcceso,
            0 AS Autenticado;
    END
END
GO

-- =============================================
-- SP: Eliminar Usuario (Eliminación lógica)
-- Descripción: Desactiva un usuario en lugar de eliminarlo
-- =============================================
CREATE OR ALTER PROCEDURE sp_EliminarUsuario
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validar que el usuario existe
        IF NOT EXISTS (SELECT 1 FROM Usuarios WHERE IdUsuario = @IdUsuario)
        BEGIN
            RAISERROR('El usuario no existe', 16, 1);
            RETURN;
        END
        
        -- No permitir eliminar al usuario administrador principal
        IF @IdUsuario = 1
        BEGIN
            RAISERROR('No se puede eliminar el usuario administrador principal', 16, 1);
            RETURN;
        END
        
        -- Desactivar el usuario
        UPDATE Usuarios
        SET Activo = 0
        WHERE IdUsuario = @IdUsuario;
        
        SELECT 1 AS Exito;
        
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();
        
        RAISERROR(@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END
GO

PRINT '✓ Stored Procedures de Usuarios creados exitosamente';
GO
