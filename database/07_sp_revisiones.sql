-- =============================================
-- Script: Stored Procedures para REVISIONES
-- Descripción: Procedimientos para aprobar/rechazar expedientes
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- SP: Aprobar Expediente
-- Descripción: Cambia el estado de un expediente a Aprobado
-- Solo coordinadores pueden ejecutar esta acción
-- =============================================
CREATE OR ALTER PROCEDURE sp_AprobarExpediente
    @IdExpediente INT,
    @IdCoordinador INT,
    @Observaciones NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EstadoActual NVARCHAR(20);
        DECLARE @IdRolCoordinador INT;
        
        -- Validar que el coordinador existe y obtener su rol
        SELECT @IdRolCoordinador = IdRol
        FROM Usuarios
        WHERE IdUsuario = @IdCoordinador AND Activo = 1;
        
        IF @IdRolCoordinador IS NULL
        BEGIN
            RAISERROR('El coordinador no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Validar que el usuario es coordinador o administrador
        IF @IdRolCoordinador NOT IN (1, 2) -- 1=Administrador, 2=Coordinador
        BEGIN
            RAISERROR('Solo coordinadores o administradores pueden aprobar expedientes', 16, 1);
            RETURN;
        END
        
        -- Validar que el expediente existe y obtener su estado
        SELECT @EstadoActual = Estado
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        IF @EstadoActual IS NULL
        BEGIN
            RAISERROR('El expediente no existe', 16, 1);
            RETURN;
        END
        
        -- Solo se puede aprobar si está En Revisión
        IF @EstadoActual <> 'En Revisión'
        BEGIN
            RAISERROR('Solo se pueden aprobar expedientes en estado En Revisión', 16, 1);
            RETURN;
        END
        
        -- Actualizar el estado del expediente
        UPDATE Expedientes
        SET Estado = 'Aprobado',
            IdCoordinadorRevision = @IdCoordinador,
            FechaRevision = GETDATE(),
            FechaModificacion = GETDATE(),
            Observaciones = CASE 
                WHEN @Observaciones IS NOT NULL 
                THEN ISNULL(Observaciones + CHAR(13) + CHAR(10), '') + @Observaciones
                ELSE Observaciones
            END
        WHERE IdExpediente = @IdExpediente;
        
        -- Registrar en el historial de revisiones
        INSERT INTO HistorialRevisiones (
            IdExpediente,
            IdCoordinador,
            AccionRealizada,
            Justificacion,
            EstadoAnterior,
            EstadoNuevo
        )
        VALUES (
            @IdExpediente,
            @IdCoordinador,
            'Aprobado',
            @Observaciones,
            @EstadoActual,
            'Aprobado'
        );
        
        SELECT 
            1 AS Exito,
            'Aprobado' AS NuevoEstado,
            SCOPE_IDENTITY() AS IdRevision;
        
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
-- SP: Rechazar Expediente
-- Descripción: Cambia el estado de un expediente a Rechazado
-- Requiere justificación obligatoria
-- =============================================
CREATE OR ALTER PROCEDURE sp_RechazarExpediente
    @IdExpediente INT,
    @IdCoordinador INT,
    @Justificacion NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        DECLARE @EstadoActual NVARCHAR(20);
        DECLARE @IdRolCoordinador INT;
        
        -- Validar que se proporcionó justificación
        IF @Justificacion IS NULL OR LTRIM(RTRIM(@Justificacion)) = ''
        BEGIN
            RAISERROR('La justificación es obligatoria para rechazar un expediente', 16, 1);
            RETURN;
        END
        
        -- Validar que el coordinador existe y obtener su rol
        SELECT @IdRolCoordinador = IdRol
        FROM Usuarios
        WHERE IdUsuario = @IdCoordinador AND Activo = 1;
        
        IF @IdRolCoordinador IS NULL
        BEGIN
            RAISERROR('El coordinador no existe o está inactivo', 16, 1);
            RETURN;
        END
        
        -- Validar que el usuario es coordinador o administrador
        IF @IdRolCoordinador NOT IN (1, 2) -- 1=Administrador, 2=Coordinador
        BEGIN
            RAISERROR('Solo coordinadores o administradores pueden rechazar expedientes', 16, 1);
            RETURN;
        END
        
        -- Validar que el expediente existe y obtener su estado
        SELECT @EstadoActual = Estado
        FROM Expedientes
        WHERE IdExpediente = @IdExpediente;
        
        IF @EstadoActual IS NULL
        BEGIN
            RAISERROR('El expediente no existe', 16, 1);
            RETURN;
        END
        
        -- Solo se puede rechazar si está En Revisión
        IF @EstadoActual <> 'En Revisión'
        BEGIN
            RAISERROR('Solo se pueden rechazar expedientes en estado En Revisión', 16, 1);
            RETURN;
        END
        
        -- Actualizar el estado del expediente
        UPDATE Expedientes
        SET Estado = 'Rechazado',
            IdCoordinadorRevision = @IdCoordinador,
            FechaRevision = GETDATE(),
            FechaModificacion = GETDATE(),
            Observaciones = ISNULL(Observaciones + CHAR(13) + CHAR(10), '') + 
                          '[RECHAZADO ' + CONVERT(VARCHAR, GETDATE(), 120) + '] ' + @Justificacion
        WHERE IdExpediente = @IdExpediente;
        
        -- Registrar en el historial de revisiones
        INSERT INTO HistorialRevisiones (
            IdExpediente,
            IdCoordinador,
            AccionRealizada,
            Justificacion,
            EstadoAnterior,
            EstadoNuevo
        )
        VALUES (
            @IdExpediente,
            @IdCoordinador,
            'Rechazado',
            @Justificacion,
            @EstadoActual,
            'Rechazado'
        );
        
        SELECT 
            1 AS Exito,
            'Rechazado' AS NuevoEstado,
            SCOPE_IDENTITY() AS IdRevision;
        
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
-- SP: Consultar Historial de Revisiones
-- Descripción: Obtiene el historial completo de revisiones
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarHistorialRevisiones
    @IdExpediente INT = NULL,
    @IdCoordinador INT = NULL,
    @AccionRealizada NVARCHAR(20) = NULL,
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        h.IdRevision,
        h.IdExpediente,
        e.NumeroExpediente,
        e.Titulo AS TituloExpediente,
        h.IdCoordinador,
        u.Nombre + ' ' + u.Apellido AS NombreCoordinador,
        u.Usuario AS UsuarioCoordinador,
        r.NombreRol AS RolCoordinador,
        h.AccionRealizada,
        h.Justificacion,
        h.FechaRevision,
        h.EstadoAnterior,
        h.EstadoNuevo,
        -- Información del técnico que registró el expediente
        t.Nombre + ' ' + t.Apellido AS NombreTecnicoRegistro
    FROM HistorialRevisiones h
    INNER JOIN Expedientes e ON h.IdExpediente = e.IdExpediente
    INNER JOIN Usuarios u ON h.IdCoordinador = u.IdUsuario
    INNER JOIN Roles r ON u.IdRol = r.IdRol
    INNER JOIN Usuarios t ON e.IdTecnicoRegistro = t.IdUsuario
    WHERE 
        (@IdExpediente IS NULL OR h.IdExpediente = @IdExpediente)
        AND (@IdCoordinador IS NULL OR h.IdCoordinador = @IdCoordinador)
        AND (@AccionRealizada IS NULL OR h.AccionRealizada = @AccionRealizada)
        AND (@FechaInicio IS NULL OR h.FechaRevision >= @FechaInicio)
        AND (@FechaFin IS NULL OR h.FechaRevision <= @FechaFin)
    ORDER BY h.FechaRevision DESC;
END
GO

-- =============================================
-- SP: Consultar Expedientes Pendientes de Revisión
-- Descripción: Obtiene todos los expedientes en estado En Revisión
-- =============================================
CREATE OR ALTER PROCEDURE sp_ConsultarExpedientesPendientesRevision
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
        u.Nombre + ' ' + u.Apellido AS NombreTecnicoRegistro,
        u.Email AS EmailTecnico,
        e.FechaRegistro,
        e.FechaModificacion,
        DATEDIFF(DAY, e.FechaModificacion, GETDATE()) AS DiasEnRevision,
        (SELECT COUNT(*) FROM Indicios WHERE IdExpediente = e.IdExpediente AND Activo = 1) AS CantidadIndicios
    FROM Expedientes e
    INNER JOIN Usuarios u ON e.IdTecnicoRegistro = u.IdUsuario
    WHERE e.Estado = 'En Revisión'
    ORDER BY e.FechaModificacion ASC;
END
GO

-- =============================================
-- SP: Obtener Estadísticas de Revisiones por Coordinador
-- Descripción: Retorna métricas de aprobaciones/rechazos por coordinador
-- =============================================
CREATE OR ALTER PROCEDURE sp_EstadisticasRevisionesPorCoordinador
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        h.IdCoordinador,
        u.Nombre + ' ' + u.Apellido AS NombreCoordinador,
        COUNT(*) AS TotalRevisiones,
        SUM(CASE WHEN h.AccionRealizada = 'Aprobado' THEN 1 ELSE 0 END) AS TotalAprobados,
        SUM(CASE WHEN h.AccionRealizada = 'Rechazado' THEN 1 ELSE 0 END) AS TotalRechazados,
        CAST(
            SUM(CASE WHEN h.AccionRealizada = 'Aprobado' THEN 1 ELSE 0 END) * 100.0 / COUNT(*)
            AS DECIMAL(5,2)
        ) AS PorcentajeAprobacion
    FROM HistorialRevisiones h
    INNER JOIN Usuarios u ON h.IdCoordinador = u.IdUsuario
    WHERE 
        (@FechaInicio IS NULL OR h.FechaRevision >= @FechaInicio)
        AND (@FechaFin IS NULL OR h.FechaRevision <= @FechaFin)
    GROUP BY h.IdCoordinador, u.Nombre, u.Apellido
    ORDER BY TotalRevisiones DESC;
END
GO

PRINT '✓ Stored Procedures de Revisiones creados exitosamente';
GO
