-- =============================================
-- Script: Stored Procedures para REPORTES
-- Descripción: Procedimientos para generar reportes y estadísticas
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

-- =============================================
-- SP: Reporte de Expedientes por Estado
-- Descripción: Genera reporte de expedientes agrupados por estado
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReporteExpedientesPorEstado
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        Estado,
        COUNT(*) AS CantidadExpedientes,
        COUNT(DISTINCT IdTecnicoRegistro) AS TecnicosInvolucrados,
        SUM((SELECT COUNT(*) FROM Indicios i WHERE i.IdExpediente = e.IdExpediente AND i.Activo = 1)) AS TotalIndicios,
        MIN(FechaRegistro) AS PrimeraFechaRegistro,
        MAX(FechaRegistro) AS UltimaFechaRegistro
    FROM Expedientes e
    WHERE 
        (@FechaInicio IS NULL OR FechaRegistro >= @FechaInicio)
        AND (@FechaFin IS NULL OR FechaRegistro <= @FechaFin)
    GROUP BY Estado
    ORDER BY 
        CASE Estado
            WHEN 'En Revisión' THEN 1
            WHEN 'Borrador' THEN 2
            WHEN 'Rechazado' THEN 3
            WHEN 'Aprobado' THEN 4
        END;
END
GO

-- =============================================
-- SP: Reporte de Expedientes por Fecha
-- Descripción: Genera reporte detallado de expedientes con filtros por fecha
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReporteExpedientesPorFecha
    @FechaInicio DATETIME,
    @FechaFin DATETIME,
    @Estado NVARCHAR(20) = NULL,
    @IdTecnico INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        e.IdExpediente,
        e.NumeroExpediente,
        e.Titulo,
        e.FechaIncidente,
        e.LugarIncidente,
        e.TipoDelito,
        e.Estado,
        t.Nombre + ' ' + t.Apellido AS TecnicoRegistro,
        e.FechaRegistro,
        CASE 
            WHEN e.IdCoordinadorRevision IS NOT NULL 
            THEN c.Nombre + ' ' + c.Apellido 
            ELSE NULL 
        END AS CoordinadorRevision,
        e.FechaRevision,
        (SELECT COUNT(*) FROM Indicios WHERE IdExpediente = e.IdExpediente AND Activo = 1) AS CantidadIndicios,
        DATEDIFF(DAY, e.FechaRegistro, ISNULL(e.FechaRevision, GETDATE())) AS DiasEnProceso
    FROM Expedientes e
    INNER JOIN Usuarios t ON e.IdTecnicoRegistro = t.IdUsuario
    LEFT JOIN Usuarios c ON e.IdCoordinadorRevision = c.IdUsuario
    WHERE 
        e.FechaRegistro BETWEEN @FechaInicio AND @FechaFin
        AND (@Estado IS NULL OR e.Estado = @Estado)
        AND (@IdTecnico IS NULL OR e.IdTecnicoRegistro = @IdTecnico)
    ORDER BY e.FechaRegistro DESC;
END
GO

-- =============================================
-- SP: Reporte de Aprobaciones y Rechazos
-- Descripción: Genera estadísticas de revisiones con filtros
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReporteAprobacionesRechazos
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL,
    @IdCoordinador INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Resumen general
    SELECT 
        'RESUMEN GENERAL' AS TipoReporte,
        COUNT(*) AS TotalRevisiones,
        SUM(CASE WHEN AccionRealizada = 'Aprobado' THEN 1 ELSE 0 END) AS TotalAprobados,
        SUM(CASE WHEN AccionRealizada = 'Rechazado' THEN 1 ELSE 0 END) AS TotalRechazados,
        CAST(
            SUM(CASE WHEN AccionRealizada = 'Aprobado' THEN 1 ELSE 0 END) * 100.0 / 
            NULLIF(COUNT(*), 0)
            AS DECIMAL(5,2)
        ) AS PorcentajeAprobacion,
        CAST(
            SUM(CASE WHEN AccionRealizada = 'Rechazado' THEN 1 ELSE 0 END) * 100.0 / 
            NULLIF(COUNT(*), 0)
            AS DECIMAL(5,2)
        ) AS PorcentajeRechazo
    FROM HistorialRevisiones
    WHERE 
        (@FechaInicio IS NULL OR FechaRevision >= @FechaInicio)
        AND (@FechaFin IS NULL OR FechaRevision <= @FechaFin)
        AND (@IdCoordinador IS NULL OR IdCoordinador = @IdCoordinador);
    
    -- Detalle por coordinador
    SELECT 
        h.IdCoordinador,
        u.Nombre + ' ' + u.Apellido AS NombreCoordinador,
        r.NombreRol,
        COUNT(*) AS TotalRevisiones,
        SUM(CASE WHEN h.AccionRealizada = 'Aprobado' THEN 1 ELSE 0 END) AS Aprobados,
        SUM(CASE WHEN h.AccionRealizada = 'Rechazado' THEN 1 ELSE 0 END) AS Rechazados,
        CAST(
            SUM(CASE WHEN h.AccionRealizada = 'Aprobado' THEN 1 ELSE 0 END) * 100.0 / 
            NULLIF(COUNT(*), 0)
            AS DECIMAL(5,2)
        ) AS PorcentajeAprobacion
    FROM HistorialRevisiones h
    INNER JOIN Usuarios u ON h.IdCoordinador = u.IdUsuario
    INNER JOIN Roles r ON u.IdRol = r.IdRol
    WHERE 
        (@FechaInicio IS NULL OR h.FechaRevision >= @FechaInicio)
        AND (@FechaFin IS NULL OR h.FechaRevision <= @FechaFin)
        AND (@IdCoordinador IS NULL OR h.IdCoordinador = @IdCoordinador)
    GROUP BY h.IdCoordinador, u.Nombre, u.Apellido, r.NombreRol
    ORDER BY TotalRevisiones DESC;
    
    -- Detalle de rechazos con justificaciones
    SELECT 
        e.NumeroExpediente,
        e.Titulo,
        u.Nombre + ' ' + u.Apellido AS Coordinador,
        h.FechaRevision,
        h.Justificacion,
        t.Nombre + ' ' + t.Apellido AS TecnicoRegistro
    FROM HistorialRevisiones h
    INNER JOIN Expedientes e ON h.IdExpediente = e.IdExpediente
    INNER JOIN Usuarios u ON h.IdCoordinador = u.IdUsuario
    INNER JOIN Usuarios t ON e.IdTecnicoRegistro = t.IdUsuario
    WHERE 
        h.AccionRealizada = 'Rechazado'
        AND (@FechaInicio IS NULL OR h.FechaRevision >= @FechaInicio)
        AND (@FechaFin IS NULL OR h.FechaRevision <= @FechaFin)
        AND (@IdCoordinador IS NULL OR h.IdCoordinador = @IdCoordinador)
    ORDER BY h.FechaRevision DESC;
END
GO

-- =============================================
-- SP: Reporte de Productividad por Técnico
-- Descripción: Estadísticas de expedientes e indicios por técnico
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReporteProductividadTecnicos
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        u.IdUsuario,
        u.Nombre + ' ' + u.Apellido AS NombreTecnico,
        u.Email,
        COUNT(DISTINCT e.IdExpediente) AS ExpedientesRegistrados,
        SUM(CASE WHEN e.Estado = 'Borrador' THEN 1 ELSE 0 END) AS EnBorrador,
        SUM(CASE WHEN e.Estado = 'En Revisión' THEN 1 ELSE 0 END) AS EnRevision,
        SUM(CASE WHEN e.Estado = 'Aprobado' THEN 1 ELSE 0 END) AS Aprobados,
        SUM(CASE WHEN e.Estado = 'Rechazado' THEN 1 ELSE 0 END) AS Rechazados,
        (SELECT COUNT(*) 
         FROM Indicios i 
         INNER JOIN Expedientes exp ON i.IdExpediente = exp.IdExpediente
         WHERE i.IdTecnicoRegistro = u.IdUsuario 
         AND i.Activo = 1
         AND (@FechaInicio IS NULL OR exp.FechaRegistro >= @FechaInicio)
         AND (@FechaFin IS NULL OR exp.FechaRegistro <= @FechaFin)
        ) AS IndiciosRegistrados,
        CAST(
            SUM(CASE WHEN e.Estado = 'Aprobado' THEN 1 ELSE 0 END) * 100.0 / 
            NULLIF(COUNT(DISTINCT e.IdExpediente), 0)
            AS DECIMAL(5,2)
        ) AS PorcentajeAprobacion
    FROM Usuarios u
    INNER JOIN Roles r ON u.IdRol = r.IdRol
    LEFT JOIN Expedientes e ON u.IdUsuario = e.IdTecnicoRegistro
        AND (@FechaInicio IS NULL OR e.FechaRegistro >= @FechaInicio)
        AND (@FechaFin IS NULL OR e.FechaRegistro <= @FechaFin)
    WHERE r.NombreRol = 'Técnico' AND u.Activo = 1
    GROUP BY u.IdUsuario, u.Nombre, u.Apellido, u.Email
    ORDER BY ExpedientesRegistrados DESC;
END
GO

-- =============================================
-- SP: Reporte de Indicios por Tipo
-- Descripción: Estadísticas de indicios agrupados por tipo
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReporteIndiciosPorTipo
    @FechaInicio DATETIME = NULL,
    @FechaFin DATETIME = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        i.TipoIndicio,
        COUNT(*) AS Cantidad,
        COUNT(DISTINCT i.IdExpediente) AS ExpedientesRelacionados,
        COUNT(DISTINCT i.IdTecnicoRegistro) AS TecnicosInvolucrados,
        CAST(COUNT(*) * 100.0 / (
            SELECT COUNT(*) 
            FROM Indicios 
            WHERE Activo = 1
            AND (@FechaInicio IS NULL OR FechaRecoleccion >= @FechaInicio)
            AND (@FechaFin IS NULL OR FechaRecoleccion <= @FechaFin)
        ) AS DECIMAL(5,2)) AS Porcentaje,
        MIN(i.FechaRecoleccion) AS PrimeraRecoleccion,
        MAX(i.FechaRecoleccion) AS UltimaRecoleccion
    FROM Indicios i
    WHERE 
        i.Activo = 1
        AND (@FechaInicio IS NULL OR i.FechaRecoleccion >= @FechaInicio)
        AND (@FechaFin IS NULL OR i.FechaRecoleccion <= @FechaFin)
    GROUP BY i.TipoIndicio
    ORDER BY Cantidad DESC;
END
GO

-- =============================================
-- SP: Dashboard Principal - Métricas Generales
-- Descripción: Retorna KPIs principales del sistema
-- =============================================
CREATE OR ALTER PROCEDURE sp_DashboardMetricasGenerales
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Total de expedientes por estado
    SELECT 
        Estado,
        COUNT(*) AS Total
    FROM Expedientes
    GROUP BY Estado;
    
    -- Totales generales
    SELECT 
        (SELECT COUNT(*) FROM Expedientes) AS TotalExpedientes,
        (SELECT COUNT(*) FROM Expedientes WHERE Estado = 'Borrador') AS ExpedientesBorrador,
        (SELECT COUNT(*) FROM Expedientes WHERE Estado = 'En Revisión') AS ExpedientesEnRevision,
        (SELECT COUNT(*) FROM Expedientes WHERE Estado = 'Aprobado') AS ExpedientesAprobados,
        (SELECT COUNT(*) FROM Expedientes WHERE Estado = 'Rechazado') AS ExpedientesRechazados,
        (SELECT COUNT(*) FROM Indicios WHERE Activo = 1) AS TotalIndicios,
        (SELECT COUNT(*) FROM Usuarios WHERE Activo = 1) AS UsuariosActivos,
        (SELECT COUNT(*) FROM HistorialRevisiones) AS TotalRevisiones;
    
    -- Actividad reciente (últimos 7 días)
    SELECT 
        'Últimos 7 días' AS Periodo,
        (SELECT COUNT(*) FROM Expedientes WHERE FechaRegistro >= DATEADD(DAY, -7, GETDATE())) AS ExpedientesRegistrados,
        (SELECT COUNT(*) FROM Indicios WHERE FechaRegistro >= DATEADD(DAY, -7, GETDATE()) AND Activo = 1) AS IndiciosRegistrados,
        (SELECT COUNT(*) FROM HistorialRevisiones WHERE FechaRevision >= DATEADD(DAY, -7, GETDATE())) AS RevisionesRealizadas;
    
    -- Top 5 técnicos más activos (por expedientes registrados)
    SELECT TOP 5
        u.Nombre + ' ' + u.Apellido AS Tecnico,
        COUNT(e.IdExpediente) AS ExpedientesRegistrados
    FROM Usuarios u
    INNER JOIN Expedientes e ON u.IdUsuario = e.IdTecnicoRegistro
    WHERE u.Activo = 1
    GROUP BY u.IdUsuario, u.Nombre, u.Apellido
    ORDER BY ExpedientesRegistrados DESC;
    
    -- Tipos de indicios más comunes (Top 10)
    SELECT TOP 10
        TipoIndicio,
        COUNT(*) AS Cantidad
    FROM Indicios
    WHERE Activo = 1
    GROUP BY TipoIndicio
    ORDER BY Cantidad DESC;
END
GO

-- =============================================
-- SP: Reporte Mensual Completo
-- Descripción: Genera un reporte completo de un mes específico
-- =============================================
CREATE OR ALTER PROCEDURE sp_ReporteMensual
    @Anio INT,
    @Mes INT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @FechaInicio DATETIME = DATEFROMPARTS(@Anio, @Mes, 1);
    DECLARE @FechaFin DATETIME = EOMONTH(@FechaInicio);
    
    -- Resumen del mes
    SELECT 
        @Anio AS Anio,
        @Mes AS Mes,
        DATENAME(MONTH, @FechaInicio) AS NombreMes,
        COUNT(DISTINCT e.IdExpediente) AS ExpedientesRegistrados,
        COUNT(DISTINCT i.IdIndicio) AS IndiciosRegistrados,
        COUNT(DISTINCT h.IdRevision) AS RevisionesRealizadas,
        SUM(CASE WHEN e.Estado = 'Aprobado' THEN 1 ELSE 0 END) AS ExpedientesAprobados,
        SUM(CASE WHEN e.Estado = 'Rechazado' THEN 1 ELSE 0 END) AS ExpedientesRechazados
    FROM Expedientes e
    LEFT JOIN Indicios i ON e.IdExpediente = i.IdExpediente AND i.Activo = 1
        AND i.FechaRegistro BETWEEN @FechaInicio AND @FechaFin
    LEFT JOIN HistorialRevisiones h ON e.IdExpediente = h.IdExpediente
        AND h.FechaRevision BETWEEN @FechaInicio AND @FechaFin
    WHERE e.FechaRegistro BETWEEN @FechaInicio AND @FechaFin;
    
    -- Desglose por técnico
    SELECT 
        u.Nombre + ' ' + u.Apellido AS Tecnico,
        COUNT(DISTINCT e.IdExpediente) AS Expedientes,
        COUNT(DISTINCT i.IdIndicio) AS Indicios
    FROM Usuarios u
    LEFT JOIN Expedientes e ON u.IdUsuario = e.IdTecnicoRegistro
        AND e.FechaRegistro BETWEEN @FechaInicio AND @FechaFin
    LEFT JOIN Indicios i ON u.IdUsuario = i.IdTecnicoRegistro
        AND i.FechaRegistro BETWEEN @FechaInicio AND @FechaFin
        AND i.Activo = 1
    WHERE u.IdRol = 3 AND u.Activo = 1 -- Técnicos
    GROUP BY u.IdUsuario, u.Nombre, u.Apellido
    ORDER BY Expedientes DESC;
END
GO

PRINT '✓ Stored Procedures de Reportes creados exitosamente';
GO
