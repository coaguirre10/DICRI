-- =============================================
-- Script: Datos de Prueba para DICRI
-- Descripción: Crea datos de ejemplo para probar el sistema
-- Autor: Sistema DICRI
-- Fecha: 22 de noviembre de 2025
-- =============================================

USE DICRI_DB;
GO

PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'CREANDO DATOS DE PRUEBA';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT '';
PRINT 'IMPORTANTE: Asegúrate de haber ejecutado los scripts de instalación primero';
PRINT '  - 00_MAESTRO_instalacion_completa.sql (o scripts 01-03)';
PRINT '  - 04_sp_usuarios.sql';
PRINT '  - 05_sp_expedientes.sql';
PRINT '  - 06_sp_indicios.sql';
PRINT '  - 07_sp_revisiones.sql';
PRINT '';
GO

-- =============================================
-- USUARIOS ADICIONALES DE PRUEBA
-- =============================================
PRINT 'Creando usuarios de prueba...';
GO

-- Técnicos adicionales
INSERT INTO Usuarios (Nombre, Apellido, Email, Usuario, Contrasena, IdRol, Telefono) VALUES
('Ana', 'Martínez', 'ana.martinez@dicri.gob.mx', 'amartinez', '$2a$10$HASH', 3, '5551112222'),
('Pedro', 'González', 'pedro.gonzalez@dicri.gob.mx', 'pgonzalez', '$2a$10$HASH', 3, '5553334444'),
('Laura', 'Fernández', 'laura.fernandez@dicri.gob.mx', 'lfernandez', '$2a$10$HASH', 3, '5555556666');
GO

-- Coordinador adicional
INSERT INTO Usuarios (Nombre, Apellido, Email, Usuario, Contrasena, IdRol, Telefono) VALUES
('Roberto', 'Sánchez', 'roberto.sanchez@dicri.gob.mx', 'rsanchez', '$2a$10$HASH', 2, '5557778888');
GO

PRINT '  ✓ Usuarios de prueba creados';
PRINT '';
GO

-- =============================================
-- EXPEDIENTES DE PRUEBA
-- =============================================
PRINT 'Creando expedientes de prueba...';
GO

DECLARE @IdTecnico1 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'mlopez');
DECLARE @IdTecnico2 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'amartinez');
DECLARE @IdTecnico3 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'pgonzalez');

-- Expediente 1: En estado Borrador
EXEC sp_InsertarExpediente
    @NumeroExpediente = 'DICRI-2025-001',
    @Titulo = 'Robo a casa habitación en Colonia Centro',
    @Descripcion = 'Robo con violencia a domicilio particular. Los sospechosos ingresaron por la ventana trasera.',
    @FechaIncidente = '2025-11-15 02:30:00',
    @LugarIncidente = 'Calle Juárez #234, Colonia Centro, CP 12345',
    @TipoDelito = 'Robo con violencia',
    @IdTecnicoRegistro = @IdTecnico1,
    @Observaciones = 'Primera intervención, vecinos reportan vehículo sospechoso';

-- Expediente 2: Será enviado a revisión
EXEC sp_InsertarExpediente
    @NumeroExpediente = 'DICRI-2025-002',
    @Titulo = 'Hallazgo de arma de fuego en vía pública',
    @Descripcion = 'Arma de fuego encontrada por ciudadano en parque público.',
    @FechaIncidente = '2025-11-18 16:00:00',
    @LugarIncidente = 'Parque Municipal, Avenida Principal s/n',
    @TipoDelito = 'Portación ilegal de arma',
    @IdTecnicoRegistro = @IdTecnico2,
    @Observaciones = 'Ciudadano reportó vía 911';

-- Expediente 3: Será enviado a revisión
EXEC sp_InsertarExpediente
    @NumeroExpediente = 'DICRI-2025-003',
    @Titulo = 'Asalto a comercio con lesiones',
    @Descripcion = 'Asalto a tienda de conveniencia con agresión a empleado.',
    @FechaIncidente = '2025-11-20 22:45:00',
    @LugarIncidente = 'Tienda OXXO, Av. Insurgentes #567',
    @TipoDelito = 'Robo agravado',
    @IdTecnicoRegistro = @IdTecnico3,
    @Observaciones = 'Video de cámaras de seguridad disponible';

-- Expediente 4: Caso antiguo ya aprobado (simulación)
EXEC sp_InsertarExpediente
    @NumeroExpediente = 'DICRI-2025-004',
    @Titulo = 'Recuperación de vehículo robado',
    @Descripcion = 'Vehículo reportado como robado fue localizado y recuperado.',
    @FechaIncidente = '2025-11-10 10:00:00',
    @LugarIncidente = 'Estacionamiento abandonado, Calle 5 de Mayo',
    @TipoDelito = 'Robo de vehículo',
    @IdTecnicoRegistro = @IdTecnico1,
    @Observaciones = 'Vehículo sin daños aparentes';

PRINT '  ✓ Expedientes de prueba creados';
PRINT '';
GO

-- =============================================
-- INDICIOS DE PRUEBA
-- =============================================
PRINT 'Creando indicios de prueba...';
GO

DECLARE @IdExp1 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-001');
DECLARE @IdExp2 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-002');
DECLARE @IdExp3 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-003');
DECLARE @IdExp4 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-004');

-- Redeclarar técnicos para esta sección
DECLARE @IdTecnico1 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'mlopez');
DECLARE @IdTecnico2 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'amartinez');
DECLARE @IdTecnico3 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'pgonzalez');

-- Indicios del Expediente 1 (Robo casa habitación)
EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp1,
    @NumeroIndicio = 'IND-001',
    @TipoIndicio = 'Huella Dactilar',
    @Descripcion = 'Huella dactilar encontrada en marco de ventana, lado exterior',
    @Color = NULL,
    @Tamano = '3x2 cm',
    @Peso = NULL,
    @UbicacionHallazgo = 'Ventana trasera de la cocina, marco de aluminio',
    @CoordenadasGPS = '19.4326,-99.1332',
    @EstadoConservacion = 'Bueno',
    @IdTecnicoRegistro = @IdTecnico1,
    @FechaRecoleccion = '2025-11-15 04:00:00',
    @Observaciones = 'Fotografiada y levantada con cinta adhesiva';

-- Indicios del Expediente 2 (Arma de fuego)
EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp2,
    @NumeroIndicio = 'IND-001',
    @TipoIndicio = 'Arma de Fuego',
    @Descripcion = 'Pistola calibre .9mm marca desconocida, número de serie limado',
    @Color = 'Negro',
    @Tamano = '18x12x3 cm',
    @Peso = 0.850,
    @UnidadPeso = 'kg',
    @UbicacionHallazgo = 'Debajo de banca en parque, área de juegos infantiles',
    @CoordenadasGPS = '19.4285,-99.1277',
    @EstadoConservacion = 'Regular',
    @IdTecnicoRegistro = @IdTecnico2,
    @FechaRecoleccion = '2025-11-18 17:00:00',
    @Observaciones = 'Arma descargada, sin cartucho en recámara';

EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp2,
    @NumeroIndicio = 'IND-002',
    @TipoIndicio = 'Municiones',
    @Descripcion = 'Cargador con 8 cartuchos calibre .9mm',
    @Color = 'Metálico',
    @Tamano = '10x3x2 cm',
    @Peso = 0.180,
    @UnidadPeso = 'kg',
    @UbicacionHallazgo = 'Junto al arma, parcialmente enterrado',
    @CoordenadasGPS = '19.4285,-99.1277',
    @EstadoConservacion = 'Bueno',
    @IdTecnicoRegistro = @IdTecnico2,
    @FechaRecoleccion = '2025-11-18 17:05:00',
    @Observaciones = 'Cartuchos sin disparar';

-- Indicios del Expediente 3 (Asalto comercio)
EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp3,
    @NumeroIndicio = 'IND-001',
    @TipoIndicio = 'Evidencia Digital',
    @Descripcion = 'Video de cámara de seguridad del establecimiento, formato MP4',
    @Color = NULL,
    @Tamano = '1920x1080 pixels, 2.5 GB',
    @Peso = NULL,
    @UbicacionHallazgo = 'Sistema DVR del establecimiento',
    @EstadoConservacion = 'Excelente',
    @IdTecnicoRegistro = @IdTecnico3,
    @FechaRecoleccion = '2025-11-20 23:30:00',
    @Observaciones = 'Respaldo en USB y nube';

EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp3,
    @NumeroIndicio = 'IND-002',
    @TipoIndicio = 'Evidencia Biológica',
    @Descripcion = 'Muestra de sangre en mostrador',
    @Color = 'Rojo oscuro',
    @Tamano = '5x3 cm mancha',
    @Peso = NULL,
    @UbicacionHallazgo = 'Mostrador de pago, lado derecho',
    @EstadoConservacion = 'Bueno',
    @IdTecnicoRegistro = @IdTecnico3,
    @FechaRecoleccion = '2025-11-20 23:45:00',
    @Observaciones = 'Tomada muestra con hisopo estéril para análisis de ADN';

EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp3,
    @NumeroIndicio = 'IND-003',
    @TipoIndicio = 'Objeto Personal',
    @Descripcion = 'Gorra de béisbol color azul con logo de equipo deportivo',
    @Color = 'Azul',
    @Tamano = 'Talla estándar adulto',
    @Peso = 0.100,
    @UnidadPeso = 'kg',
    @UbicacionHallazgo = 'Abandonada en el piso junto a puerta de salida',
    @EstadoConservacion = 'Bueno',
    @IdTecnicoRegistro = @IdTecnico3,
    @FechaRecoleccion = '2025-11-21 00:00:00',
    @Observaciones = 'Posible prenda del sospechoso, enviada a laboratorio para análisis de cabello';

-- Indicios del Expediente 4 (Vehículo recuperado)
EXEC sp_InsertarIndicio
    @IdExpediente = @IdExp4,
    @NumeroIndicio = 'IND-001',
    @TipoIndicio = 'Vehículo',
    @Descripcion = 'Vehículo Honda Civic 2020, color blanco, placas ABC-123-D',
    @Color = 'Blanco',
    @Tamano = '4.5m x 1.8m x 1.4m',
    @Peso = 1300.000,
    @UnidadPeso = 'kg',
    @UbicacionHallazgo = 'Estacionamiento abandonado, sector norte',
    @CoordenadasGPS = '19.4512,-99.1453',
    @EstadoConservacion = 'Bueno',
    @IdTecnicoRegistro = @IdTecnico1,
    @FechaRecoleccion = '2025-11-10 11:00:00',
    @Observaciones = 'Vehículo coincide con reporte de robo, enviado a corralón oficial';

PRINT '  ✓ Indicios de prueba creados';
PRINT '';
GO

-- =============================================
-- ENVIAR EXPEDIENTES A REVISIÓN
-- =============================================
PRINT 'Procesando expedientes a revisión...';
GO

DECLARE @IdExp1 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-001');
DECLARE @IdExp2 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-002');
DECLARE @IdExp3 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-003');
DECLARE @IdExp4 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-004');

DECLARE @IdTecnico1 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'mlopez');
DECLARE @IdTecnico2 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'amartinez');
DECLARE @IdTecnico3 INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'pgonzalez');

-- Enviar expediente 2 a revisión
EXEC sp_EnviarExpedienteARevision
    @IdExpediente = @IdExp2,
    @IdTecnico = @IdTecnico2;

-- Enviar expediente 3 a revisión
EXEC sp_EnviarExpedienteARevision
    @IdExpediente = @IdExp3,
    @IdTecnico = @IdTecnico3;

-- Enviar expediente 4 a revisión
EXEC sp_EnviarExpedienteARevision
    @IdExpediente = @IdExp4,
    @IdTecnico = @IdTecnico1;

PRINT '  ✓ Expedientes enviados a revisión';
PRINT '';
GO

-- =============================================
-- APROBAR Y RECHAZAR EXPEDIENTES
-- =============================================
PRINT 'Procesando revisiones...';
GO

DECLARE @IdExp2 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-002');
DECLARE @IdExp4 INT = (SELECT IdExpediente FROM Expedientes WHERE NumeroExpediente = 'DICRI-2025-004');
DECLARE @IdCoordinador INT = (SELECT IdUsuario FROM Usuarios WHERE Usuario = 'jperez');

-- Aprobar expediente 4
EXEC sp_AprobarExpediente
    @IdExpediente = @IdExp4,
    @IdCoordinador = @IdCoordinador,
    @Observaciones = 'Expediente completo y bien documentado. Vehículo recuperado exitosamente.';

PRINT '  ✓ Expediente 4 aprobado';

-- Rechazar expediente 2 (para que se pueda corregir)
EXEC sp_RechazarExpediente
    @IdExpediente = @IdExp2,
    @IdCoordinador = @IdCoordinador,
    @Justificacion = 'Faltan fotografías del lugar del hallazgo. Se requiere agregar croquis de ubicación y completar datos del ciudadano que reportó.';

PRINT '  ✓ Expediente 2 rechazado (requiere correcciones)';
PRINT '';
GO

-- =============================================
-- RESUMEN DE DATOS CREADOS
-- =============================================
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT 'RESUMEN DE DATOS DE PRUEBA CREADOS';
PRINT '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━';
PRINT '';
GO

-- Contar registros
PRINT 'Total de registros:';
SELECT 'Usuarios' as Tabla, COUNT(*) as Total FROM Usuarios WHERE Activo = 1
UNION ALL
SELECT 'Expedientes', COUNT(*) FROM Expedientes
UNION ALL
SELECT 'Indicios', COUNT(*) FROM Indicios WHERE Activo = 1
UNION ALL
SELECT 'Revisiones', COUNT(*) FROM HistorialRevisiones;
GO

PRINT '';
GO

-- Estado de expedientes
PRINT 'Estado de expedientes:';
SELECT Estado, COUNT(*) as Cantidad
FROM Expedientes
GROUP BY Estado
ORDER BY Estado;
GO

PRINT '';
GO

-- Expedientes por técnico
PRINT 'Expedientes por técnico:';
SELECT 
    u.Nombre + ' ' + u.Apellido as Tecnico,
    COUNT(e.IdExpediente) as TotalExpedientes
FROM Usuarios u
LEFT JOIN Expedientes e ON u.IdUsuario = e.IdTecnicoRegistro
WHERE u.IdRol = 3 AND u.Activo = 1
GROUP BY u.Nombre, u.Apellido
ORDER BY TotalExpedientes DESC;
GO

PRINT '';
GO

PRINT '✓ DATOS DE PRUEBA CREADOS EXITOSAMENTE';
PRINT '';
PRINT 'Puedes probar las siguientes consultas:';
PRINT '  - EXEC sp_ConsultarExpedientes;';
PRINT '  - EXEC sp_ConsultarExpedientesPendientesRevision;';
PRINT '  - EXEC sp_DashboardMetricasGenerales;';
PRINT '  - EXEC sp_ReporteProductividadTecnicos;';
PRINT '';
GO
