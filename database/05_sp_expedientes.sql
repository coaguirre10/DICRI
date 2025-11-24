-- =============================================
-- Script: Stored Procedures para EXPEDIENTES
-- Descripción: Procedimientos almacenados CRUD para la tabla Expedientes
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- SP: Insertar Expediente
-- Descripción: Crea un nuevo expediente en estado Borrador
-- =============================================
CREATE OR ALTER PROCEDURE sp_InsertarExpediente
    @NumeroExpediente NVARCHAR(50),
    @Titulo NVARCHAR(200),
    @Descripcion NVARCHAR(MAX) = NULL,
    @FechaIncidente DATETIME,
    @LugarIncidente NVARCHAR(300),
    @TipoDelito NVARCHAR(100) = NULL,
    @IdTecnicoRegistro INT,
    @Observaciones NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Validar que el técnico existe y está activo
        IF NOT EXISTS (SELECT 1 FROM Usuarios WHERE IdUsuario = @IdTecnicoRegistro AND Activo = 1)
        BEGIN
            RAISERROR('El técnico especificado no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Validar que el número de expediente no esté duplicado
        IF EXISTS (SELECT 1 FROM Expedientes WHERE NumeroExpediente = @NumeroExpediente)
        BEGIN
            RAISERROR('El número de expediente ya está registrado', 16, 1);
            RETURN;
        END
        
        -- Insertar el expediente
        INSERT INTO Expedientes (
            NumeroExpediente,
            Titulo,
            Descripcion,
            FechaIncidente,
            LugarIncidente,
            TipoDelito,
            Estado,
            IdTecnicoRegistro,
            Observaciones
        )
        VALUES (
            @NumeroExpediente,
            @Titulo,
            @Descripcion,
            @FechaIncidente,
            @LugarIncidente,
            @TipoDelito,
            'Borrador',
            @IdTecnicoRegistro,
            @Observaciones
        );
        
        -- Retornar el ID del expediente creado
        SELECT SCOPE_IDENTITY() AS IdExpediente;
        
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
-- SP: Actualizar Expediente
-- Descripción: Actualiza los datos de un expediente
-- Solo se puede actualizar si está en estado Borrador o Rechazado
-- =============================================
CREATE OR ALTER PROCEDURE sp_ActualizarExpediente
    @IdExpediente INT,
    @Titulo NVARCHAR(200),
    @Descripcion NVARCHAR(MAX) = NULL,
    @FechaIncidente DATETIME,
    @LugarIncidente NVARCHAR(300),
    @TipoDelito NVARCHAR(100) = NULL,
    @Observaciones NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EstadoActual NVARCHAR(20);
        
        -- Validar que el expediente existe y obtener su estado
        SELECT @EstadoActual = Estado
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        IF @EstadoActual IS NULL
        BEGIN
            RAISERROR('El expediente no existe', 16, 1);
            RETURN;
        END
        
        -- Solo permitir actualización si está en Borrador o Rechazado
        IF @EstadoActual NOT IN ('Borrador', 'Rechazado')
        BEGIN
            RAISERROR('Solo se pueden actualizar expedientes en estado Borrador o Rechazado', 16, 1);
            RETURN;
        END
        
        -- Actualizar el expediente
        UPDATE Expedientes
        SET Titulo = @Titulo,
            Descripcion = @Descripcion,
            FechaIncidente = @FechaIncidente,
            LugarIncidente = @LugarIncidente,
            TipoDelito = @TipoDelito,
            Observaciones = @Observaciones,
            FechaModificacion = GETDATE()
        WHERE IdExpediente = @IdExpediente;
        
        SELECT @IdExpediente AS IdExpediente;
        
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
-- SP: Enviar Expediente a Revisión
-- Descripción: Cambia el estado de un expediente de Borrador a En Revisión
-- =============================================
CREATE OR ALTER PROCEDURE sp_EnviarExpedienteARevision
    @IdExpediente INT,
    @IdTecnico INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EstadoActual NVARCHAR(20);
        DECLARE @IdTecnicoRegistro INT;
        
        -- Validar que el expediente existe
        SELECT @EstadoActual = Estado, @IdTecnicoRegistro = IdTecnicoRegistro
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        IF @EstadoActual IS NULL
        BEGIN
            RAISERROR('El expediente no existe', 16, 1);
            RETURN;
        END
        
        -- Validar que el técnico es quien registró el expediente
        IF @IdTecnicoRegistro <> @IdTecnico
        BEGIN
            RAISERROR('Solo el técnico que registró el expediente puede enviarlo a revisión', 16, 1);
            RETURN;
        END
        
        -- Solo permitir envío a revisión desde Borrador o Rechazado
        IF @EstadoActual NOT IN ('Borrador', 'Rechazado')
        BEGIN
            RAISERROR('Solo se pueden enviar a revisión expedientes en estado Borrador o Rechazado', 16, 1);
            RETURN;
        END
        
        -- Validar que el expediente tenga al menos un indicio
        IF NOT EXISTS (SELECT 1 FROM Indicios WHERE IdExpediente = @IdExpediente AND Activo = 1)
        BEGIN
            RAISERROR('El expediente debe tener al menos un indicio registrado antes de enviarse a revisión', 16, 1);
            RETURN;
        END
        
        -- Cambiar estado a En Revisión
        UPDATE Expedientes
        SET Estado = 'En Revisión',
            FechaModificacion = GETDATE()
        WHERE IdExpediente = @IdExpediente;
        
        SELECT 1 AS Exito, 'En Revisión' AS NuevoEstado;
        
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
-- SP: Consultar Expedientes
-- Descripción: Obtiene la lista de expedientes con filtros opcionales
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarExpedientes
    @IdExpediente INT = NULL,
    @Estado NVARCHAR(20) = NULL,
    @IdTecnicoRegistro INT = NULL,
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL,
    @BusquedaTexto NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        e.IdExpediente,
        e.NumeroExpediente,
        e.Titulo,
        e.Descripcion,
        e.FechaIncidente,
        e.LugarIncidente,
        e.TipoDelito,
        e.Estado,
        e.IdTecnicoRegistro,
        t.Nombre + ' ' + t.Apellido AS NombreTecnicoRegistro,
        t.Usuario AS UsuarioTecnico,
        e.FechaRegistro,
        e.FechaModificacion,
        e.IdCoordinadorRevision,
        CASE 
            WHEN e.IdCoordinadorRevision IS NOT NULL 
            THEN c.Nombre + ' ' + c.Apellido 
            ELSE NULL 
        END AS NombreCoordinadorRevision,
        e.FechaRevision,
        e.Observaciones,
        (SELECT COUNT(*) FROM Indicios WHERE IdExpediente = e.IdExpediente AND Activo = 1) AS CantidadIndicios
    FROM Expedientes e
    INNER JOIN Usuarios t ON e.IdTecnicoRegistro = t.IdUsuario
    LEFT JOIN Usuarios c ON e.IdCoordinadorRevision = c.IdUsuario
    WHERE 
        (@IdExpediente IS NULL OR e.IdExpediente = @IdExpediente)
        AND (@Estado IS NULL OR e.Estado = @Estado)
        AND (@IdTecnicoRegistro IS NULL OR e.IdTecnicoRegistro = @IdTecnicoRegistro)
        AND (@FechaInicio IS NULL OR e.FechaRegistro >= @FechaInicio)
        AND (@FechaFin IS NULL OR e.FechaRegistro <= @FechaFin)
        AND (
            @BusquedaTexto IS NULL 
            OR e.NumeroExpediente LIKE '%' + @BusquedaTexto + '%'
            OR e.Titulo LIKE '%' + @BusquedaTexto + '%'
            OR e.Descripcion LIKE '%' + @BusquedaTexto + '%'
            OR e.LugarIncidente LIKE '%' + @BusquedaTexto + '%'
        )
    ORDER BY e.FechaRegistro DESC;
END
GO

-- =============================================
-- SP: Consultar Detalle Completo de Expediente
-- Descripción: Obtiene toda la información de un expediente con sus indicios
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarDetalleExpediente
    @IdExpediente INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Datos del expediente
    SELECT 
        e.IdExpediente,
        e.NumeroExpediente,
        e.Titulo,
        e.Descripcion,
        e.FechaIncidente,
        e.LugarIncidente,
        e.TipoDelito,
        e.Estado,
        e.IdTecnicoRegistro,
        t.Nombre + ' ' + t.Apellido AS NombreTecnicoRegistro,
        t.Usuario AS UsuarioTecnico,
        t.Email AS EmailTecnico,
        e.FechaRegistro,
        e.FechaModificacion,
        e.IdCoordinadorRevision,
        CASE 
            WHEN e.IdCoordinadorRevision IS NOT NULL 
            THEN c.Nombre + ' ' + c.Apellido 
            ELSE NULL 
        END AS NombreCoordinadorRevision,
        e.FechaRevision,
        e.Observaciones
    FROM Expedientes e
    INNER JOIN Usuarios t ON e.IdTecnicoRegistro = t.IdUsuario
    LEFT JOIN Usuarios c ON e.IdCoordinadorRevision = c.IdUsuario
    WHERE e.IdExpediente = @IdExpediente;
    
    -- Indicios del expediente
    SELECT 
        i.IdIndicio,
        i.NumeroIndicio,
        i.TipoIndicio,
        i.Descripcion,
        i.Color,
        i.Tamano,
        i.Peso,
        i.UnidadPeso,
        i.UbicacionHallazgo,
        i.CoordenadasGPS,
        i.EstadoConservacion,
        i.IdTecnicoRegistro,
        u.Nombre + ' ' + u.Apellido AS NombreTecnicoRegistro,
        i.FechaRecoleccion,
        i.FechaRegistro,
        i.Observaciones,
        i.RutaFotografia
    FROM Indicios i
    INNER JOIN Usuarios u ON i.IdTecnicoRegistro = u.IdUsuario
    WHERE i.IdExpediente = @IdExpediente AND i.Activo = 1
    ORDER BY i.NumeroIndicio;
    
    -- Historial de revisiones
    SELECT 
        h.IdRevision,
        h.IdCoordinador,
        u.Nombre + ' ' + u.Apellido AS NombreCoordinador,
        h.AccionRealizada,
        h.Justificacion,
        h.FechaRevision,
        h.EstadoAnterior,
        h.EstadoNuevo
    FROM HistorialRevisiones h
    INNER JOIN Usuarios u ON h.IdCoordinador = u.IdUsuario
    WHERE h.IdExpediente = @IdExpediente
    ORDER BY h.FechaRevision DESC;
END
GO

-- =============================================
-- SP: Eliminar Expediente
-- Descripción: Elimina un expediente (solo si está en Borrador)
-- =============================================
CREATE OR ALTER PROCEDURE sp_EliminarExpediente
    @IdExpediente INT,
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EstadoActual NVARCHAR(20);
        DECLARE @IdTecnicoRegistro INT;
        
        -- Validar que el expediente existe
        SELECT @EstadoActual = Estado, @IdTecnicoRegistro = IdTecnicoRegistro
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        IF @EstadoActual IS NULL
        BEGIN
            RAISERROR('El expediente no existe', 16, 1);
            RETURN;
        END
        
        -- Solo permitir eliminación de expedientes en Borrador
        IF @EstadoActual <> 'Borrador'
        BEGIN
            RAISERROR('Solo se pueden eliminar expedientes en estado Borrador', 16, 1);
            RETURN;
        END
        
        -- Validar que el usuario es el técnico que registró o es administrador
        DECLARE @IdRolUsuario INT;
        SELECT @IdRolUsuario = IdRol FROM Usuarios WHERE IdUsuario = @IdUsuario;
        
        IF @IdTecnicoRegistro <> @IdUsuario AND @IdRolUsuario <> 1 -- 1 = Administrador
        BEGIN
            RAISERROR('Solo el técnico que registró el expediente o un administrador puede eliminarlo', 16, 1);
            RETURN;
        END
        
        -- Eliminar el expediente (cascade eliminará los indicios)
        DELETE FROM Expedientes WHERE IdExpediente = @IdExpediente;
        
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

PRINT '✓ Stored Procedures de Expedientes creados exitosamente';
GO
