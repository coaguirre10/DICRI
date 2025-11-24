# 🐳 Guía de Instalación con Docker

Esta guía te ayudará a configurar SQL Server en Docker y ejecutar la base de datos DICRI.

## Prerrequisitos

- Docker Desktop instalado y corriendo
- Azure Data Studio instalado
- Al menos 4GB de RAM disponible

## Paso 1: Levantar SQL Server en Docker

### Opción A: Usando docker run

```bash
docker run -e "ACCEPT_EULA=Y" \
  -e "MSSQL_SA_PASSWORD=YourStrongP@ssw0rd!" \
  -p 1433:1433 \
  --name sqlserver_dicri \
  --hostname sqlserver \
  -d mcr.microsoft.com/mssql/server:2019-latest
```

### Opción B: Usando docker-compose (Recomendado)

Crear archivo `docker-compose.yml`:

```yaml
version: '3.8'

services:
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2019-latest
    container_name: sqlserver_dicri
    hostname: sqlserver
    environment:
      - ACCEPT_EULA=Y
      - MSSQL_SA_PASSWORD=YourStrongP@ssw0rd!
      - MSSQL_PID=Developer
    ports:
      - "1433:1433"
    volumes:
      - sqlserver_data:/var/opt/mssql
      - ./backup:/var/opt/mssql/backup
    restart: unless-stopped

volumes:
  sqlserver_data:
```

Ejecutar:

```bash
docker-compose up -d
```

### Verificar que el contenedor está corriendo

```bash
docker ps
```

Deberías ver algo como:

```
CONTAINER ID   IMAGE                                        STATUS
abc123def456   mcr.microsoft.com/mssql/server:2019-latest   Up 2 minutes
```

### Ver logs del contenedor

```bash
docker logs sqlserver_dicri
```

Busca el mensaje: `SQL Server is now ready for client connections`

## Paso 2: Conectar con Azure Data Studio

1. **Abrir Azure Data Studio**

2. **Crear nueva conexión:**
   - Haz clic en "New Connection" o presiona `Ctrl+Shift+N`

3. **Configurar la conexión:**
   ```
   Connection Type: Microsoft SQL Server
   Server: localhost,1433
   Authentication Type: SQL Login
   User name: sa
   Password: YourStrongP@ssw0rd!
   Encrypt: Optional
   Trust server certificate: Yes
   ```

4. **Probar conexión:**
   - Haz clic en "Connect"
   - Si todo está bien, verás la conexión en el panel izquierdo

## Paso 3: Ejecutar Scripts de la Base de Datos

### Opción A: Script Maestro (Recomendado)

1. En Azure Data Studio, haz clic derecho en la conexión
2. Selecciona "New Query"
3. Abre el archivo: `00_MAESTRO_instalacion_completa.sql`
4. Ejecuta el script completo: `F5` o clic en "Run"
5. Verifica los mensajes de confirmación

6. **Ejecutar Stored Procedures:**
   - Abre y ejecuta `04_sp_usuarios.sql`
   - Abre y ejecuta `05_sp_expedientes.sql`
   - Abre y ejecuta `06_sp_indicios.sql`
   - Abre y ejecuta `07_sp_revisiones.sql`
   - Abre y ejecuta `08_sp_reportes.sql`

### Opción B: Script por Script

Ejecuta en orden:

```sql
-- 1. Crear base de datos
-- Abrir y ejecutar: 01_crear_base_datos.sql

-- 2. Crear tablas
-- Abrir y ejecutar: 02_crear_tablas.sql

-- 3. Datos iniciales
-- Abrir y ejecutar: 03_datos_iniciales.sql

-- 4-8. Procedimientos almacenados
-- Ejecutar cada archivo 04-08 en orden
```

## Paso 4: Verificar la Instalación

Ejecuta estas consultas para verificar:

```sql
-- Usar la base de datos
USE DICRI_DB;
GO

-- Verificar tablas
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- Verificar stored procedures
SELECT ROUTINE_NAME 
FROM INFORMATION_SCHEMA.ROUTINES 
WHERE ROUTINE_TYPE = 'PROCEDURE'
ORDER BY ROUTINE_NAME;

-- Verificar datos iniciales
SELECT * FROM Roles;

SELECT 
    u.Usuario,
    u.Nombre + ' ' + u.Apellido AS NombreCompleto,
    r.NombreRol,
    u.Email
FROM Usuarios u
INNER JOIN Roles r ON u.IdRol = r.IdRol;

-- Dashboard de métricas
EXEC sp_DashboardMetricasGenerales;
```

Si todo está correcto, deberías ver:
- ✅ 5 tablas creadas
- ✅ 26+ procedimientos almacenados
- ✅ 3 roles
- ✅ 3 usuarios (admin, coordinador, técnico)

## 🎯 Comandos Útiles de Docker

### Ver contenedores corriendo
```bash
docker ps
```

### Detener el contenedor
```bash
docker stop sqlserver_dicri
```

### Iniciar el contenedor
```bash
docker start sqlserver_dicri
```

### Ver logs en tiempo real
```bash
docker logs -f sqlserver_dicri
```

### Entrar al contenedor (terminal)
```bash
docker exec -it sqlserver_dicri /bin/bash
```

### Ejecutar comandos SQL desde terminal
```bash
docker exec -it sqlserver_dicri /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P 'YourStrongP@ssw0rd!' \
  -Q "SELECT name FROM sys.databases"
```

### Eliminar el contenedor (¡CUIDADO! Se pierden datos)
```bash
docker stop sqlserver_dicri
docker rm sqlserver_dicri
```

### Eliminar volumen de datos (¡CUIDADO! Se pierden datos permanentemente)
```bash
docker volume rm sqlserver_data
```

## 🔄 Backup y Restore

### Crear Backup

```sql
BACKUP DATABASE DICRI_DB
TO DISK = '/var/opt/mssql/backup/DICRI_DB.bak'
WITH FORMAT, 
     MEDIANAME = 'DICRI_Backup',
     NAME = 'Full Backup of DICRI_DB';
GO
```

El backup se guardará en tu carpeta local `./backup/DICRI_DB.bak`

### Restaurar Backup

```sql
RESTORE DATABASE DICRI_DB
FROM DISK = '/var/opt/mssql/backup/DICRI_DB.bak'
WITH REPLACE;
GO
```

## ❌ Solución de Problemas

### Error: "Cannot connect to localhost,1433"

**Solución:**
```bash
# Verificar que el contenedor está corriendo
docker ps

# Ver logs para errores
docker logs sqlserver_dicri

# Verificar puerto
netstat -an | grep 1433
```

### Error: "Login failed for user 'sa'"

**Solución:**
- Verifica que la contraseña sea correcta
- La contraseña debe cumplir requisitos de complejidad:
  - Mínimo 8 caracteres
  - Mayúsculas, minúsculas, números y símbolos

### Error: "Database already exists"

**Solución:**
```sql
-- Eliminar la base de datos existente
USE master;
GO
ALTER DATABASE DICRI_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
DROP DATABASE DICRI_DB;
GO
```

### Contenedor se reinicia constantemente

**Solución:**
```bash
# Ver los logs para identificar el error
docker logs sqlserver_dicri

# Común: Falta de recursos
# Asignar más RAM a Docker Desktop (mínimo 4GB)
```

## 🔐 Seguridad

### Cambiar contraseña de SA

```sql
ALTER LOGIN sa WITH PASSWORD = 'NuevaContraseñaSegura!123';
GO
```

### Crear usuario específico para la aplicación

```sql
USE DICRI_DB;
GO

CREATE LOGIN dicri_app WITH PASSWORD = 'AppP@ssw0rd!123';
GO

CREATE USER dicri_app FOR LOGIN dicri_app;
GO

-- Dar permisos específicos
ALTER ROLE db_datareader ADD MEMBER dicri_app;
ALTER ROLE db_datawriter ADD MEMBER dicri_app;
ALTER ROLE db_executor ADD MEMBER dicri_app;
GO
```

## 📊 Monitoreo

### Ver uso de recursos

```bash
docker stats sqlserver_dicri
```

### Ver tamaño de la base de datos

```sql
SELECT 
    name AS DatabaseName,
    size * 8 / 1024 AS SizeMB
FROM sys.master_files
WHERE database_id = DB_ID('DICRI_DB');
```

### Ver conexiones activas

```sql
SELECT 
    session_id,
    login_name,
    host_name,
    program_name,
    login_time,
    status
FROM sys.dm_exec_sessions
WHERE database_id = DB_ID('DICRI_DB');
```

---

## 🎓 Próximos Pasos

Una vez que tengas la base de datos funcionando:

1. ✅ Probar los procedimientos almacenados
2. ✅ Crear datos de prueba
3. ✅ Configurar backups automáticos
4. ⏳ Desarrollar el backend (Node.js + Express)
5. ⏳ Desarrollar el frontend (React)

---

**¿Listo?** Continúa con la [guía de testing](TESTING.md) para probar la base de datos.
