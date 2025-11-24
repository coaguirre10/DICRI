-- =============================================
-- Script: Stored Procedures para INDICIOS
-- Descripción: Procedimientos almacenados CRUD para la tabla Indicios
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- SP: Insertar Indicio
-- Descripción: Registra un nuevo indicio en un expediente
-- =============================================
CREATE OR ALTER PROCEDURE sp_InsertarIndicio
    @IdExpediente INT,
    @NumeroIndicio NVARCHAR(50),
    @TipoIndicio NVARCHAR(100),
    @Descripcion NVARCHAR(MAX),
    @Color NVARCHAR(50) = NULL,
    @Tamano NVARCHAR(100) = NULL,
    @Peso DECIMAL(10,3) = NULL,
    @UnidadPeso NVARCHAR(10) = 'kg',
    @UbicacionHallazgo NVARCHAR(300),
    @CoordenadasGPS NVARCHAR(100) = NULL,
    @EstadoConservacion NVARCHAR(50) = NULL,
    @IdTecnicoRegistro INT,
    @FechaRecoleccion DATETIME,
    @Observaciones NVARCHAR(MAX) = NULL,
    @RutaFotografia NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EstadoExpediente NVARCHAR(20);
        
        -- Validar que el expediente existe y obtener su estado
        SELECT @EstadoExpediente = Estado
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        IF @EstadoExpediente IS NULL
        BEGIN
            RAISERROR('El expediente no existe', 16, 1);
            RETURN;
        END
        
        -- Solo permitir agregar indicios a expedientes en Borrador o Rechazado
        IF @EstadoExpediente NOT IN ('Borrador', 'Rechazado')
        BEGIN
            RAISERROR('Solo se pueden agregar indicios a expedientes en estado Borrador o Rechazado', 16, 1);
            RETURN;
        END
        
        -- Validar que el técnico existe y está activo
        IF NOT EXISTS (SELECT 1 FROM Usuarios WHERE IdUsuario = @IdTecnicoRegistro AND Activo = 1)
        BEGIN
            RAISERROR('El técnico especificado no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Validar que el número de indicio no esté duplicado en este expediente
        IF EXISTS (SELECT 1 FROM Indicios WHERE IdExpediente = @IdExpediente AND NumeroIndicio = @NumeroIndicio)
        BEGIN
            RAISERROR('El número de indicio ya existe en este expediente', 16, 1);
            RETURN;
        END
        
        -- Insertar el indicio
        INSERT INTO Indicios (
            IdExpediente,
            NumeroIndicio,
            TipoIndicio,
            Descripcion,
            Color,
            Tamano,
            Peso,
            UnidadPeso,
            UbicacionHallazgo,
            CoordenadasGPS,
            EstadoConservacion,
            IdTecnicoRegistro,
            FechaRecoleccion,
            Observaciones,
            RutaFotografia
        )
        VALUES (
            @IdExpediente,
            @NumeroIndicio,
            @TipoIndicio,
            @Descripcion,
            @Color,
            @Tamano,
            @Peso,
            @UnidadPeso,
            @UbicacionHallazgo,
            @CoordenadasGPS,
            @EstadoConservacion,
            @IdTecnicoRegistro,
            @FechaRecoleccion,
            @Observaciones,
            @RutaFotografia
        );
        
        -- Retornar el ID del indicio creado
        SELECT SCOPE_IDENTITY() AS IdIndicio;
        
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
-- SP: Actualizar Indicio
-- Descripción: Actualiza los datos de un indicio existente
-- =============================================
CREATE OR ALTER PROCEDURE sp_ActualizarIndicio
    @IdIndicio INT,
    @TipoIndicio NVARCHAR(100),
    @Descripcion NVARCHAR(MAX),
    @Color NVARCHAR(50) = NULL,
    @Tamano NVARCHAR(100) = NULL,
    @Peso DECIMAL(10,3) = NULL,
    @UnidadPeso NVARCHAR(10) = 'kg',
    @UbicacionHallazgo NVARCHAR(300),
    @CoordenadasGPS NVARCHAR(100) = NULL,
    @EstadoConservacion NVARCHAR(50) = NULL,
    @FechaRecoleccion DATETIME,
    @Observaciones NVARCHAR(MAX) = NULL,
    @RutaFotografia NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @IdExpediente INT;
        DECLARE @EstadoExpediente NVARCHAR(20);
        
        -- Validar que el indicio existe y obtener el expediente
        SELECT @IdExpediente = IdExpediente
        FROM Indicios
        WHERE IdIndicio = @IdIndicio AND Activo = 1;
        
        IF @IdExpediente IS NULL
        BEGIN
            RAISERROR('El indicio no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Verificar estado del expediente
        SELECT @EstadoExpediente = Estado
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        -- Solo permitir actualización si el expediente está en Borrador o Rechazado
        IF @EstadoExpediente NOT IN ('Borrador', 'Rechazado')
        BEGIN
            RAISERROR('Solo se pueden actualizar indicios de expedientes en estado Borrador o Rechazado', 16, 1);
            RETURN;
        END
        
        -- Actualizar el indicio
        UPDATE Indicios
        SET TipoIndicio = @TipoIndicio,
            Descripcion = @Descripcion,
            Color = @Color,
            Tamano = @Tamano,
            Peso = @Peso,
            UnidadPeso = @UnidadPeso,
            UbicacionHallazgo = @UbicacionHallazgo,
            CoordenadasGPS = @CoordenadasGPS,
            EstadoConservacion = @EstadoConservacion,
            FechaRecoleccion = @FechaRecoleccion,
            Observaciones = @Observaciones,
            RutaFotografia = @RutaFotografia,
            FechaModificacion = GETDATE()
        WHERE IdIndicio = @IdIndicio;
        
        SELECT @IdIndicio AS IdIndicio;
        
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
-- SP: Consultar Indicios
-- Descripción: Obtiene la lista de indicios con filtros opcionales
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarIndicios
    @IdIndicio INT = NULL,
    @IdExpediente INT = NULL,
    @TipoIndicio NVARCHAR(100) = NULL,
    @FechaRecoleccionInicio DATETIME = NULL,
    @FechaRecoleccionFin DATETIME = NULL,
    @BusquedaTexto NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        i.IdIndicio,
        i.IdExpediente,
        e.NumeroExpediente,
        e.Titulo AS TituloExpediente,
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
        i.FechaModificacion,
        i.Observaciones,
        i.RutaFotografia,
        i.Activo
    FROM Indicios i
    INNER JOIN Expedientes e ON i.IdExpediente = e.IdExpediente
    INNER JOIN Usuarios u ON i.IdTecnicoRegistro = u.IdUsuario
    WHERE 
        i.Activo = 1
        AND (@IdIndicio IS NULL OR i.IdIndicio = @IdIndicio)
        AND (@IdExpediente IS NULL OR i.IdExpediente = @IdExpediente)
        AND (@TipoIndicio IS NULL OR i.TipoIndicio = @TipoIndicio)
        AND (@FechaRecoleccionInicio IS NULL OR i.FechaRecoleccion >= @FechaRecoleccionInicio)
        AND (@FechaRecoleccionFin IS NULL OR i.FechaRecoleccion <= @FechaRecoleccionFin)
        AND (
            @BusquedaTexto IS NULL 
            OR i.NumeroIndicio LIKE '%' + @BusquedaTexto + '%'
            OR i.TipoIndicio LIKE '%' + @BusquedaTexto + '%'
            OR i.Descripcion LIKE '%' + @BusquedaTexto + '%'
            OR i.UbicacionHallazgo LIKE '%' + @BusquedaTexto + '%'
        )
    ORDER BY e.NumeroExpediente, i.NumeroIndicio;
END
GO

-- =============================================
-- SP: Consultar Indicios por Expediente
-- Descripción: Obtiene todos los indicios de un expediente específico
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarIndiciosPorExpediente
    @IdExpediente INT
AS
BEGIN
    SET NOCOUNT ON;
    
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
        u.Usuario AS UsuarioTecnico,
        i.FechaRecoleccion,
        i.FechaRegistro,
        i.FechaModificacion,
        i.Observaciones,
        i.RutaFotografia
    FROM Indicios i
    INNER JOIN Usuarios u ON i.IdTecnicoRegistro = u.IdUsuario
    WHERE i.IdExpediente = @IdExpediente AND i.Activo = 1
    ORDER BY i.NumeroIndicio;
END
GO

-- =============================================
-- SP: Eliminar Indicio (Eliminación lógica)
-- Descripción: Desactiva un indicio en lugar de eliminarlo
-- =============================================
CREATE OR ALTER PROCEDURE sp_EliminarIndicio
    @IdIndicio INT,
    @IdUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @IdExpediente INT;
        DECLARE @EstadoExpediente NVARCHAR(20);
        DECLARE @IdTecnicoRegistro INT;
        
        -- Validar que el indicio existe
        SELECT @IdExpediente = IdExpediente, @IdTecnicoRegistro = IdTecnicoRegistro
        FROM Indicios
        WHERE IdIndicio = @IdIndicio AND Activo = 1;
        
        IF @IdExpediente IS NULL
        BEGIN
            RAISERROR('El indicio no existe o ya está inactivo', 16, 1);
            RETURN;
        END
        
        -- Verificar estado del expediente
        SELECT @EstadoExpediente = Estado
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        -- Solo permitir eliminación si el expediente está en Borrador o Rechazado
        IF @EstadoExpediente NOT IN ('Borrador', 'Rechazado')
        BEGIN
            RAISERROR('Solo se pueden eliminar indicios de expedientes en estado Borrador o Rechazado', 16, 1);
            RETURN;
        END
        
        -- Validar que el usuario es el técnico que registró o es administrador
        DECLARE @IdRolUsuario INT;
        SELECT @IdRolUsuario = IdRol FROM Usuarios WHERE IdUsuario = @IdUsuario;
        
        IF @IdTecnicoRegistro <> @IdUsuario AND @IdRolUsuario <> 1 -- 1 = Administrador
        BEGIN
            RAISERROR('Solo el técnico que registró el indicio o un administrador puede eliminarlo', 16, 1);
            RETURN;
        END
        
        -- Desactivar el indicio
        UPDATE Indicios
        SET Activo = 0,
            FechaModificacion = GETDATE()
        WHERE IdIndicio = @IdIndicio;
        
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
-- SP: Obtener Tipos de Indicios más Comunes
-- Descripción: Retorna estadísticas de tipos de indicios
-- =============================================
CREATE OR ALTER PROCEDURE sp_ObtenerEstadisticasTiposIndicios
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        TipoIndicio,
        COUNT(*) AS Cantidad,
        CAST(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Indicios WHERE Activo = 1) AS DECIMAL(5,2)) AS Porcentaje
    FROM Indicios
    WHERE Activo = 1
    GROUP BY TipoIndicio
    ORDER BY Cantidad DESC;
END
GO

PRINT '✓ Stored Procedures de Indicios creados exitosamente';
GO
