# Base de Datos - Sistema DICRI

## 📋 Descripción

Base de datos SQL Server para el Sistema de Gestión de Evidencias de la DICRI (Dirección de Investigación Criminal). Este sistema permite el registro, control y seguimiento de expedientes y sus indicios, con un flujo de aprobación coordinado.

## 🗂️ Estructura de la Base de Datos

### Tablas Principales

#### 1. **Roles**
Define los roles de usuario en el sistema.
- `IdRol` (PK): Identificador único
- `NombreRol`: Administrador, Coordinador, Técnico
- `Descripcion`: Descripción del rol
- `Activo`: Estado del rol

#### 2. **Usuarios**
Almacena información del personal de DICRI.
- `IdUsuario` (PK): Identificador único
- `Nombre`, `Apellido`: Datos personales
- `Email`, `Usuario`: Credenciales de acceso
- `Contrasena`: Hash de contraseña
- `IdRol` (FK): Rol asignado
- `Telefono`: Contacto
- `FechaCreacion`, `UltimoAcceso`: Auditoría
- `Activo`: Estado del usuario

#### 3. **Expedientes**
Registros de casos DICRI.
- `IdExpediente` (PK): Identificador único
- `NumeroExpediente`: Número de caso (único)
- `Titulo`, `Descripcion`: Información del caso
- `FechaIncidente`: Fecha del incidente
- `LugarIncidente`: Ubicación del evento
- `TipoDelito`: Clasificación del delito
- `Estado`: Borrador | En Revisión | Aprobado | Rechazado
- `IdTecnicoRegistro` (FK): Técnico que registra
- `IdCoordinadorRevision` (FK): Coordinador que revisa
- `FechaRegistro`, `FechaModificacion`, `FechaRevision`: Auditoría
- `Observaciones`: Notas adicionales

#### 4. **Indicios**
Evidencias recolectadas en cada expediente.
- `IdIndicio` (PK): Identificador único
- `IdExpediente` (FK): Expediente asociado
- `NumeroIndicio`: Número dentro del expediente
- `TipoIndicio`: Clasificación (Arma, Huella, etc.)
- `Descripcion`: Descripción detallada
- `Color`, `Tamano`, `Peso`: Características físicas
- `UbicacionHallazgo`: Dónde se encontró
- `CoordenadasGPS`: Ubicación geográfica (opcional)
- `EstadoConservacion`: Estado del indicio
- `IdTecnicoRegistro` (FK): Técnico que registra
- `FechaRecoleccion`: Fecha de recolección
- `RutaFotografia`: Ruta de imagen del indicio
- `Activo`: Eliminación lógica

#### 5. **HistorialRevisiones**
Registro de aprobaciones/rechazos de expedientes.
- `IdRevision` (PK): Identificador único
- `IdExpediente` (FK): Expediente revisado
- `IdCoordinador` (FK): Coordinador que revisa
- `AccionRealizada`: Aprobado | Rechazado
- `Justificacion`: Motivo (obligatorio para rechazos)
- `FechaRevision`: Fecha de la revisión
- `EstadoAnterior`, `EstadoNuevo`: Trazabilidad

## 🔄 Flujo de Estados de Expedientes

```
Borrador → En Revisión → Aprobado
                ↓
            Rechazado → (vuelve a edición) → En Revisión
```

### Reglas de Negocio

1. **Borrador**: Estado inicial, permite edición completa
2. **En Revisión**: Requiere al menos 1 indicio, no permite edición
3. **Aprobado**: Estado final, no permite modificaciones
4. **Rechazado**: Requiere justificación, permite correcciones

## 📦 Procedimientos Almacenados

### Usuarios (04_sp_usuarios.sql)

| Procedimiento | Descripción |
|--------------|-------------|
| `sp_InsertarUsuario` | Registra nuevo usuario |
| `sp_ActualizarUsuario` | Actualiza datos de usuario |
| `sp_CambiarContrasenaUsuario` | Cambia contraseña |
| `sp_ConsultarUsuarios` | Lista usuarios con filtros |
| `sp_AutenticarUsuario` | Valida credenciales de login |
| `sp_EliminarUsuario` | Desactiva usuario (eliminación lógica) |

### Expedientes (05_sp_expedientes.sql)

| Procedimiento | Descripción |
|--------------|-------------|
| `sp_InsertarExpediente` | Crea nuevo expediente |
| `sp_ActualizarExpediente` | Actualiza expediente (solo Borrador/Rechazado) |
| `sp_EnviarExpedienteARevision` | Cambia estado a "En Revisión" |
| `sp_ConsultarExpedientes` | Lista expedientes con filtros |
| `sp_ConsultarDetalleExpediente` | Obtiene expediente completo con indicios |
| `sp_EliminarExpediente` | Elimina expediente (solo Borrador) |

### Indicios (06_sp_indicios.sql)

| Procedimiento | Descripción |
|--------------|-------------|
| `sp_InsertarIndicio` | Registra nuevo indicio |
| `sp_ActualizarIndicio` | Actualiza indicio existente |
| `sp_ConsultarIndicios` | Lista indicios con filtros |
| `sp_ConsultarIndiciosPorExpediente` | Obtiene indicios de un expediente |
| `sp_EliminarIndicio` | Desactiva indicio |
| `sp_ObtenerEstadisticasTiposIndicios` | Estadísticas de tipos de indicios |

### Revisiones (07_sp_revisiones.sql)

| Procedimiento | Descripción |
|--------------|-------------|
| `sp_AprobarExpediente` | Aprueba expediente en revisión |
| `sp_RechazarExpediente` | Rechaza expediente (requiere justificación) |
| `sp_ConsultarHistorialRevisiones` | Historial de revisiones |
| `sp_ConsultarExpedientesPendientesRevision` | Lista expedientes "En Revisión" |
| `sp_EstadisticasRevisionesPorCoordinador` | Métricas de coordinadores |

### Reportes (08_sp_reportes.sql)

| Procedimiento | Descripción |
|--------------|-------------|
| `sp_ReporteExpedientesPorEstado` | Expedientes agrupados por estado |
| `sp_ReporteExpedientesPorFecha` | Expedientes en rango de fechas |
| `sp_ReporteAprobacionesRechazos` | Estadísticas de revisiones |
| `sp_ReporteProductividadTecnicos` | Productividad por técnico |
| `sp_ReporteIndiciosPorTipo` | Estadísticas de indicios |
| `sp_DashboardMetricasGenerales` | KPIs generales del sistema |
| `sp_ReporteMensual` | Reporte completo mensual |

## 🚀 Instalación

### Prerrequisitos

- Docker con SQL Server 2019+ corriendo
- Azure Data Studio o SQL Server Management Studio
- Acceso a la instancia de SQL Server

### Opción 1: Instalación Rápida (Script Maestro)

1. Abre Azure Data Studio
2. Conéctate a tu instancia de SQL Server
3. Ejecuta el script: `00_MAESTRO_instalacion_completa.sql`
4. Luego ejecuta los scripts de procedimientos almacenados en orden:
   - `04_sp_usuarios.sql`
   - `05_sp_expedientes.sql`
   - `06_sp_indicios.sql`
   - `07_sp_revisiones.sql`
   - `08_sp_reportes.sql`

### Opción 2: Instalación Manual (Paso a Paso)

Ejecuta los scripts en el siguiente orden:

```bash
01_crear_base_datos.sql       # Crea la BD DICRI_DB
02_crear_tablas.sql            # Crea tablas e índices
03_datos_iniciales.sql         # Inserta roles y usuario admin
04_sp_usuarios.sql             # SP de usuarios
05_sp_expedientes.sql          # SP de expedientes
06_sp_indicios.sql             # SP de indicios
07_sp_revisiones.sql           # SP de revisiones
08_sp_reportes.sql             # SP de reportes
```

### Verificación de Instalación

```sql
-- Verificar tablas creadas
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE';

-- Verificar procedimientos almacenados
SELECT ROUTINE_NAME 
FROM INFORMATION_SCHEMA.ROUTINES 
WHERE ROUTINE_TYPE = 'PROCEDURE';

-- Verificar datos iniciales
SELECT * FROM Roles;
SELECT Usuario, Email, r.NombreRol 
FROM Usuarios u 
INNER JOIN Roles r ON u.IdRol = r.IdRol;
```

## 🔐 Credenciales por Defecto

**⚠️ IMPORTANTE: Cambiar en producción**

```
Usuario: admin
Contraseña: Admin123!
Email: admin@dicri.gob.mx
```

## 📊 Modelo Entidad-Relación

```
┌─────────┐
│  Roles  │
└────┬────┘
     │
     │ 1:N
     │
┌────▼────────┐
│  Usuarios   │
└────┬────┬───┘
     │    │
     │    └─────────────────────┐
     │                          │
     │ 1:N                      │ 1:N
     │                          │
┌────▼─────────┐          ┌────▼──────────────┐
│ Expedientes  │◄─────────┤ HistorialRevisiones│
└────┬─────────┘   1:N    └───────────────────┘
     │
     │ 1:N
     │
┌────▼────────┐
│  Indicios   │
└─────────────┘
```

## 🛠️ Mantenimiento

### Backup de Base de Datos

```sql
BACKUP DATABASE DICRI_DB
TO DISK = '/var/opt/mssql/backup/DICRI_DB.bak'
WITH FORMAT, MEDIANAME = 'DICRI_Backup', NAME = 'Full Backup of DICRI_DB';
```

### Restaurar Base de Datos

```sql
RESTORE DATABASE DICRI_DB
FROM DISK = '/var/opt/mssql/backup/DICRI_DB.bak'
WITH REPLACE;
```

### Limpiar Datos de Prueba

```sql
-- Eliminar todos los datos excepto roles y usuario admin
DELETE FROM HistorialRevisiones;
DELETE FROM Indicios;
DELETE FROM Expedientes;
DELETE FROM Usuarios WHERE IdUsuario > 1;
```

## 📝 Ejemplos de Uso

### Crear un Expediente

```sql
EXEC sp_InsertarExpediente
    @NumeroExpediente = 'EXP-2025-001',
    @Titulo = 'Robo a casa habitación',
    @Descripcion = 'Robo con violencia en domicilio particular',
    @FechaIncidente = '2025-11-20 14:30:00',
    @LugarIncidente = 'Calle Principal #123, Col. Centro',
    @TipoDelito = 'Robo',
    @IdTecnicoRegistro = 3,
    @Observaciones = 'Primera intervención';
```

### Registrar un Indicio

```sql
EXEC sp_InsertarIndicio
    @IdExpediente = 1,
    @NumeroIndicio = 'IND-001',
    @TipoIndicio = 'Huella Dactilar',
    @Descripcion = 'Huella encontrada en ventana de acceso',
    @Color = NULL,
    @Tamano = '3x2 cm',
    @UbicacionHallazgo = 'Ventana principal, lado exterior',
    @IdTecnicoRegistro = 3,
    @FechaRecoleccion = '2025-11-20 15:00:00';
```

### Aprobar un Expediente

```sql
EXEC sp_AprobarExpediente
    @IdExpediente = 1,
    @IdCoordinador = 2,
    @Observaciones = 'Expediente completo y bien documentado';
```

### Generar Reporte Mensual

```sql
EXEC sp_ReporteMensual
    @Anio = 2025,
    @Mes = 11;
```

## 🔍 Consultas Útiles

### Dashboard de Métricas

```sql
EXEC sp_DashboardMetricasGenerales;
```

### Expedientes Pendientes de Revisión

```sql
EXEC sp_ConsultarExpedientesPendientesRevision;
```

### Productividad de Técnicos

```sql
EXEC sp_ReporteProductividadTecnicos
    @FechaInicio = '2025-11-01',
    @FechaFin = '2025-11-30';
```

## 📞 Soporte

Para dudas o problemas con la base de datos, contactar al equipo de desarrollo.

---

**Versión:** 1.0.0  
**Fecha de creación:** 22 de noviembre de 2025  
**Última actualización:** 22 de noviembre de 2025
