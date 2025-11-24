# 📘 Manual Técnico - Sistema DICRI

**Sistema de Gestión de Evidencias Digitales**  
**División de Investigación de Cibercrímenes (DICRI)**

---

**Versión:** 2.0.0  
**Fecha:** 23 de noviembre de 2025  
**Autor:** Cristian Aguirre  
**Estado:** Producción (80% completado)

---

## 📋 Tabla de Contenidos

1. [Información General](#1-información-general)
2. [Arquitectura del Sistema](#2-arquitectura-del-sistema)
3. [Requisitos Técnicos](#3-requisitos-técnicos)
4. [Base de Datos](#4-base-de-datos)
5. [Backend API](#5-backend-api)
6. [Frontend](#6-frontend)
7. [Instalación y Configuración](#7-instalación-y-configuración)
8. [Guía de Uso](#8-guía-de-uso)
9. [Seguridad](#9-seguridad)
10. [Troubleshooting](#10-troubleshooting)
11. [Mantenimiento](#11-mantenimiento)
12. [Anexos](#12-anexos)

---

## 1. Información General

### 1.1 Descripción del Sistema

El Sistema de Gestión de Evidencias DICRI es una aplicación web integral diseñada para el registro, control y seguimiento de expedientes e indicios de investigación criminal. Implementa un flujo de trabajo completo con revisión y aprobación de evidencias digitales.

### 1.2 Objetivos

- Digitalizar el proceso de registro de expedientes e indicios
- Implementar un flujo de revisión y aprobación estructurado
- Generar reportes y estadísticas automatizadas
- Garantizar la trazabilidad y auditoría de todas las operaciones
- Mejorar la eficiencia operativa de DICRI

### 1.3 Alcance

**Funcionalidades Implementadas:**
- ✅ Autenticación y autorización basada en roles
- ✅ CRUD completo de Expedientes
- ✅ CRUD completo de Indicios
- ✅ Sistema de revisión y aprobación
- ✅ Generación de reportes estadísticos
- ✅ Dashboard con métricas en tiempo real
- ✅ Gestión de usuarios (Administradores)
- ✅ Auditoría de cambios de estado

**Módulos en Desarrollo:**
- 🔄 Interfaz completa de gestión de expedientes
- 🔄 Interfaz de reportes avanzados
- 🔄 Subida de archivos adjuntos

---

## 2. Arquitectura del Sistema

### 2.1 Diagrama de Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│                     CAPA DE PRESENTACIÓN                     │
│                                                               │
│   ┌─────────────────────────────────────────────────────┐   │
│   │  Frontend (React 18 + Vite + Tailwind CSS)          │   │
│   │  - Login / Dashboard                                 │   │
│   │  - Gestión de Expedientes                           │   │
│   │  - Gestión de Indicios                              │   │
│   │  - Reportes y Estadísticas                          │   │
│   └─────────────────────────────────────────────────────┘   │
│                          ↕ HTTP/REST                         │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                    CAPA DE APLICACIÓN                        │
│                                                               │
│   ┌─────────────────────────────────────────────────────┐   │
│   │  Backend API (Node.js + Express)                    │   │
│   │  ┌──────────────┐  ┌──────────────┐                │   │
│   │  │ Controllers  │  │  Middleware  │                │   │
│   │  │ - Auth       │  │  - JWT Auth  │                │   │
│   │  │ - Expedientes│  │  - CORS      │                │   │
│   │  │ - Indicios   │  │  - Helmet    │                │   │
│   │  │ - Reportes   │  │  - Errors    │                │   │
│   │  │ - Usuarios   │  └──────────────┘                │   │
│   │  └──────────────┘                                   │   │
│   │  ┌──────────────┐  ┌──────────────┐                │   │
│   │  │  Services    │  │   Routes     │                │   │
│   │  │ - Business   │  │  - API v1    │                │   │
│   │  │   Logic      │  │  - Swagger   │                │   │
│   │  └──────────────┘  └──────────────┘                │   │
│   └─────────────────────────────────────────────────────┘   │
│                          ↕ JDBC/mssql                        │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                      CAPA DE DATOS                           │
│                                                               │
│   ┌─────────────────────────────────────────────────────┐   │
│   │  SQL Server 2022                                    │   │
│   │  ┌────────────────────────────────────────────┐    │   │
│   │  │  Tablas:                                   │    │   │
│   │  │  - Roles                                   │    │   │
│   │  │  - Usuarios                                │    │   │
│   │  │  - Expedientes                             │    │   │
│   │  │  - Indicios                                │    │   │
│   │  │  - HistorialRevisiones                     │    │   │
│   │  └────────────────────────────────────────────┘    │   │
│   │  ┌────────────────────────────────────────────┐    │   │
│   │  │  Stored Procedures (26):                   │    │   │
│   │  │  - sp_AutenticarUsuario                    │    │   │
│   │  │  - sp_Consultar/Crear/Actualizar/Eliminar  │    │   │
│   │  │  - sp_EnviarRevision / Aprobar / Rechazar  │    │   │
│   │  │  - sp_Reportes y Estadísticas              │    │   │
│   │  └────────────────────────────────────────────┘    │   │
│   └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

### 2.2 Tecnologías Utilizadas

| Componente | Tecnología | Versión | Propósito |
|------------|-----------|---------|-----------|
| **Base de Datos** | SQL Server | 2022 | Almacenamiento relacional |
| **Backend Runtime** | Node.js | 18.x | Servidor de aplicación |
| **Backend Framework** | Express | 4.21.2 | API REST |
| **ORM/Driver** | mssql | 10.0.1 | Conexión a SQL Server |
| **Autenticación** | JWT | 9.0.2 | Tokens de sesión |
| **Encriptación** | bcryptjs | 2.4.3 | Hash de contraseñas |
| **Documentación API** | Swagger UI | 5.0.1 | OpenAPI 3.0 |
| **Frontend Framework** | React | 18.2.0 | UI Components |
| **Build Tool** | Vite | 5.4.21 | Bundler moderno |
| **Routing** | React Router | 6.20.0 | Navegación SPA |
| **HTTP Client** | Axios | 1.6.2 | Peticiones API |
| **Estilos** | Tailwind CSS | 3.4.13 | Utility-first CSS |
| **Contenedores** | Docker | 24.x | Orquestación |
| **Web Server** | Nginx | 1.25 | Servidor de producción |
| **Testing** | Jest | 29.7.0 | Pruebas unitarias |

---

## 3. Requisitos Técnicos

### 3.1 Hardware Mínimo

**Servidor de Desarrollo:**
- CPU: 2 cores
- RAM: 4 GB
- Disco: 20 GB SSD
- Red: 10 Mbps

**Servidor de Producción:**
- CPU: 4 cores
- RAM: 8 GB
- Disco: 100 GB SSD
- Red: 100 Mbps

### 3.2 Software Requerido

**Para Desarrollo:**
- macOS 12+ / Windows 10+ / Linux
- Docker Desktop 4.25+
- Node.js 18.19.0+
- npm 9.0+
- Git 2.40+
- Azure Data Studio o SSMS
- Visual Studio Code (recomendado)

**Para Producción:**
- Docker Engine 24.0+
- Docker Compose 2.0+
- Certificado SSL/TLS

### 3.3 Puertos Utilizados

| Servicio | Puerto | Protocolo | Descripción |
|----------|--------|-----------|-------------|
| SQL Server | 1433 | TCP | Base de datos |
| Backend API | 5001 | HTTP | API REST |
| Frontend | 3000 | HTTP | Aplicación web |
| Swagger UI | 5001 | HTTP | /api-docs |

---

## 4. Base de Datos

### 4.1 Diagrama de Base de Datos

```sql
┌─────────────────┐
│     Roles       │
├─────────────────┤
│ IdRol (PK)      │
│ Nombre          │
│ Descripcion     │
└────────┬────────┘
         │
         │ 1:N
         │
┌────────▼────────┐
│    Usuarios     │
├─────────────────┤
│ IdUsuario (PK)  │
│ Usuario         │
│ Contrasena      │
│ Nombre          │
│ Apellido        │
│ Email           │
│ IdRol (FK)      │
│ Activo          │
│ FechaCreacion   │
└────────┬────────┘
         │
         │ 1:N
         │
┌────────▼────────────┐
│    Expedientes      │
├─────────────────────┤
│ IdExpediente (PK)   │
│ NumeroExpediente    │
│ Titulo              │
│ Descripcion         │
│ FechaIncidente      │
│ LugarIncidente      │
│ TipoDelito          │
│ Estado              │
│ IdCreador (FK)      │
│ FechaCreacion       │
│ FechaActualizacion  │
│ Observaciones       │
└──────────┬──────────┘
           │
           │ 1:N
           │
    ┌──────▼──────────┐
    │    Indicios     │
    ├─────────────────┤
    │ IdIndicio (PK)  │
    │ IdExpediente(FK)│
    │ NumeroIndicio   │
    │ Descripcion     │
    │ TipoIndicio     │
    │ Ubicacion       │
    │ FechaRecoleccion│
    │ Estado          │
    │ Observaciones   │
    └─────────────────┘

┌───────────────────────────┐
│  HistorialRevisiones      │
├───────────────────────────┤
│ IdHistorial (PK)          │
│ IdExpediente (FK)         │
│ IdRevisor (FK)            │
│ EstadoAnterior            │
│ EstadoNuevo               │
│ Accion                    │
│ MotivoRechazo             │
│ FechaRevision             │
└───────────────────────────┘
```

### 4.2 Tablas Principales

#### Roles
Almacena los tipos de usuario del sistema.
- **Administrador:** Control total del sistema
- **Coordinador:** Revisión y aprobación
- **Técnico:** Registro de expedientes

#### Usuarios
Usuarios del sistema con credenciales de acceso.
- Contraseñas encriptadas con bcrypt
- Relación con Roles (Many-to-One)

#### Expedientes
Casos de investigación registrados.
- Estados: Borrador, En Revisión, Aprobado, Rechazado
- Trazabilidad completa de cambios

#### Indicios
Evidencias asociadas a expedientes.
- Numeración automática por expediente
- Estados sincronizados con expediente

#### HistorialRevisiones
Auditoría de cambios de estado.
- Registro de aprobaciones/rechazos
- Motivos de rechazo documentados

### 4.3 Stored Procedures Principales

**Autenticación:**
- `sp_AutenticarUsuario` - Login de usuarios
- `sp_CambiarContrasenaUsuario` - Cambio de contraseña

**Usuarios:**
- `sp_ConsultarUsuarios` - Listar usuarios
- `sp_ConsultarUsuarioPorId` - Detalle de usuario
- `sp_CrearUsuario` - Crear nuevo usuario
- `sp_ActualizarUsuario` - Modificar usuario
- `sp_EliminarUsuario` - Desactivar usuario

**Expedientes:**
- `sp_ConsultarExpedientes` - Listar expedientes
- `sp_ConsultarExpedientePorId` - Detalle de expediente
- `sp_CrearExpediente` - Crear expediente
- `sp_ActualizarExpediente` - Modificar expediente
- `sp_EliminarExpediente` - Eliminar expediente
- `sp_EnviarExpedienteRevision` - Enviar a revisión
- `sp_AprobarExpediente` - Aprobar expediente
- `sp_RechazarExpediente` - Rechazar con motivo

**Indicios:**
- `sp_ConsultarIndicios` - Listar indicios
- `sp_ConsultarIndiciosPorExpediente` - Indicios de un expediente
- `sp_ConsultarIndicioPorId` - Detalle de indicio
- `sp_CrearIndicio` - Crear indicio
- `sp_ActualizarIndicio` - Modificar indicio
- `sp_EliminarIndicio` - Eliminar indicio

**Reportes:**
- `sp_DashboardMetricasGenerales` - Métricas del dashboard
- `sp_EstadisticasPorEstado` - Distribución por estado
- `sp_ReporteMensual` - Reporte del mes
- `sp_HistorialRevisionesPorExpediente` - Auditoría

---

## 5. Backend API

### 5.1 Arquitectura Backend

El backend sigue el patrón **MVC (Model-View-Controller)** adaptado para APIs REST:

```
src/
├── config/          # Configuración (BD, Swagger)
├── controllers/     # Controladores (Request handling)
├── services/        # Servicios (Business logic)
├── routes/          # Rutas (Endpoints)
├── middleware/      # Middleware (Auth, Errors)
└── server.js        # Entry point
```

### 5.2 Endpoints Disponibles

#### Autenticación (`/api/v1/auth`)

| Método | Endpoint | Descripción | Auth |
|--------|----------|-------------|------|
| POST | `/auth/login` | Iniciar sesión | No |
| GET | `/auth/me` | Usuario actual | Sí |
| POST | `/auth/change-password` | Cambiar contraseña | Sí |
| POST | `/auth/logout` | Cerrar sesión | Sí |

#### Expedientes (`/api/v1/expedientes`)

| Método | Endpoint | Descripción | Roles |
|--------|----------|-------------|-------|
| GET | `/expedientes` | Listar expedientes | Todos |
| GET | `/expedientes/:id` | Detalle expediente | Todos |
| POST | `/expedientes` | Crear expediente | Técnico, Admin |
| PUT | `/expedientes/:id` | Actualizar expediente | Creador, Admin |
| DELETE | `/expedientes/:id` | Eliminar expediente | Creador, Admin |
| PUT | `/expedientes/:id/enviar-revision` | Enviar a revisión | Creador |
| PUT | `/expedientes/:id/aprobar` | Aprobar expediente | Coordinador, Admin |
| PUT | `/expedientes/:id/rechazar` | Rechazar expediente | Coordinador, Admin |

#### Indicios (`/api/v1/indicios`)

| Método | Endpoint | Descripción | Roles |
|--------|----------|-------------|-------|
| GET | `/indicios` | Listar indicios | Todos |
| GET | `/indicios/expediente/:id` | Indicios por expediente | Todos |
| GET | `/indicios/:id` | Detalle indicio | Todos |
| POST | `/indicios` | Crear indicio | Técnico, Admin |
| PUT | `/indicios/:id` | Actualizar indicio | Creador, Admin |
| DELETE | `/indicios/:id` | Eliminar indicio | Creador, Admin |

#### Usuarios (`/api/v1/usuarios`)

| Método | Endpoint | Descripción | Roles |
|--------|----------|-------------|-------|
| GET | `/usuarios` | Listar usuarios | Admin |
| GET | `/usuarios/:id` | Detalle usuario | Admin |
| POST | `/usuarios` | Crear usuario | Admin |
| PUT | `/usuarios/:id` | Actualizar usuario | Admin |
| DELETE | `/usuarios/:id` | Desactivar usuario | Admin |

#### Reportes (`/api/v1/reportes`)

| Método | Endpoint | Descripción | Roles |
|--------|----------|-------------|-------|
| GET | `/reportes/dashboard` | Métricas generales | Coordinador, Admin |
| GET | `/reportes/estadisticas` | Estadísticas por estado | Coordinador, Admin |
| GET | `/reportes/mensual` | Reporte mensual | Coordinador, Admin |

### 5.3 Autenticación JWT

**Flujo de Autenticación:**

1. Usuario envía credenciales a `/auth/login`
2. Backend valida en BD (bcrypt)
3. Si válido, genera token JWT (24h)
4. Cliente almacena token
5. Incluye token en header: `Authorization: Bearer <token>`
6. Middleware valida token en cada petición

**Estructura del Token:**
```json
{
  "idUsuario": 1,
  "usuario": "admin",
  "idRol": 1,
  "nombreRol": "Administrador",
  "iat": 1700000000,
  "exp": 1700086400
}
```

### 5.4 Manejo de Errores

Errores estandarizados con códigos HTTP:

```json
{
  "success": false,
  "message": "Mensaje descriptivo del error",
  "error": "Detalles técnicos (solo en desarrollo)"
}
```

**Códigos HTTP:**
- `200` OK - Operación exitosa
- `201` Created - Recurso creado
- `400` Bad Request - Datos inválidos
- `401` Unauthorized - No autenticado
- `403` Forbidden - Sin permisos
- `404` Not Found - Recurso no encontrado
- `500` Internal Server Error - Error del servidor

---

## 6. Frontend

### 6.1 Estructura Frontend

```
frontend/src/
├── pages/           # Páginas de la aplicación
│   ├── Login.jsx    # Página de login
│   └── Dashboard.jsx # Dashboard principal
├── services/        # Servicios API
│   └── api.js       # Cliente Axios configurado
├── App.jsx          # Componente raíz
├── main.jsx         # Entry point
└── index.css        # Estilos globales (Tailwind)
```

### 6.2 Flujo de Navegación

```
┌─────────────┐
│   Login     │ ──── Autenticación exitosa ────┐
└─────────────┘                                 │
       │                                        │
       │ Token inválido/expirado                │
       │                                        ▼
       │                              ┌─────────────────┐
       └──────────────────────────────┤   Dashboard     │
                                      └─────────────────┘
                                               │
                      ┌────────────────────────┼────────────────────────┐
                      │                        │                        │
              ┌───────▼────────┐      ┌───────▼────────┐      ┌───────▼────────┐
              │  Expedientes   │      │    Indicios    │      │    Reportes    │
              └────────────────┘      └────────────────┘      └────────────────┘
```

### 6.3 Componentes Principales

#### Login.jsx
- Formulario de autenticación
- Validación de campos
- Almacenamiento de token en localStorage
- Redirección a Dashboard

#### Dashboard.jsx
- Verificación de autenticación
- Menú de navegación
- Cierre de sesión
- (En desarrollo: Widgets de métricas)

#### api.js
- Cliente Axios configurado
- Base URL: `http://localhost:5001/api/v1`
- Interceptor de autenticación automática
- Manejo de errores centralizado

---

## 7. Instalación y Configuración

### 7.1 Instalación con Docker (Recomendado)

**Paso 1: Clonar el repositorio**
```bash
git clone <repositorio>
cd Proyecto_DICRI
```

**Paso 2: Configurar variables de entorno**
```bash
# Copiar archivos de ejemplo
cp .env.example .env
cp backend/.env.example backend/.env

# Editar si es necesario (valores por defecto funcionan)
```

**Paso 3: Iniciar todos los servicios**
```bash
# Opción A: Con Makefile
make up

# Opción B: Con Docker Compose
docker-compose up -d

# Opción C: Con script de inicio
./START.sh
```

**Paso 4: Inicializar la base de datos**
```bash
# Ejecutar scripts de BD
make db-init

# O manualmente en Azure Data Studio:
# Conectar a localhost:1433 (sa/Cris1090)
# Ejecutar: database/00_MAESTRO_instalacion_completa.sql
```

**Paso 5: Verificar servicios**
```bash
# Ver contenedores corriendo
docker ps

# Ver logs
docker-compose logs -f
```

**Paso 6: Acceder a la aplicación**
- Frontend: http://localhost:3000
- Backend: http://localhost:5001
- Swagger: http://localhost:5001/api-docs
- SQL Server: localhost:1433

### 7.2 Instalación Manual (Sin Docker)

**Paso 1: Instalar SQL Server**
- Descargar SQL Server 2022 Developer Edition
- Instalar con autenticación mixta
- Crear usuario `sa` con password `Cris1090`

**Paso 2: Crear base de datos**
```sql
-- En SSMS o Azure Data Studio
-- Ejecutar: database/00_MAESTRO_instalacion_completa.sql
```

**Paso 3: Configurar Backend**
```bash
cd backend

# Instalar dependencias
npm install

# Configurar .env
cp .env.example .env
# Editar DB_SERVER, DB_PORT, DB_USER, DB_PASSWORD

# Iniciar servidor
npm run dev
```

**Paso 4: Configurar Frontend**
```bash
cd frontend

# Instalar dependencias
npm install

# Iniciar servidor de desarrollo
npm run dev
```

### 7.3 Variables de Entorno

**Backend (.env):**
```env
# Servidor
PORT=5001
NODE_ENV=development

# Base de Datos
DB_SERVER=localhost
DB_PORT=1433
DB_DATABASE=DICRI_DB
DB_USER=sa
DB_PASSWORD=Cris1090
DB_ENCRYPT=false
DB_TRUST_SERVER_CERTIFICATE=true

# JWT
JWT_SECRET=dicri_super_secret_key_change_in_production_2024
JWT_EXPIRES_IN=24h

# CORS
CORS_ORIGIN=http://localhost:3000
```

---

## 8. Guía de Uso

### 8.1 Roles y Permisos

| Funcionalidad | Técnico | Coordinador | Administrador |
|---------------|---------|-------------|---------------|
| Crear expedientes | ✅ | ✅ | ✅ |
| Editar expedientes propios | ✅ | ❌ | ✅ |
| Enviar a revisión | ✅ | ❌ | ✅ |
| Aprobar/Rechazar | ❌ | ✅ | ✅ |
| Ver todos los expedientes | ❌ | ✅ | ✅ |
| Gestionar usuarios | ❌ | ❌ | ✅ |
| Ver reportes | ❌ | ✅ | ✅ |

### 8.2 Flujo de Trabajo

**1. Registro de Expediente (Técnico)**
```
POST /api/v1/expedientes
{
  "numeroExpediente": "EXP-2025-001",
  "titulo": "Fraude Electrónico",
  "descripcion": "Caso de suplantación de identidad",
  "fechaIncidente": "2025-11-20",
  "lugarIncidente": "Ciudad de Guatemala",
  "tipoDelito": "Fraude",
  "observaciones": "Requiere análisis forense"
}
```

**2. Registro de Indicios**
```
POST /api/v1/indicios
{
  "idExpediente": 1,
  "descripcion": "Teléfono móvil Samsung",
  "tipoIndicio": "Dispositivo Electrónico",
  "ubicacion": "Bodega de evidencias",
  "fechaRecoleccion": "2025-11-20",
  "observaciones": "Extraer datos de WhatsApp"
}
```

**3. Enviar a Revisión**
```
PUT /api/v1/expedientes/1/enviar-revision
```

**4. Aprobar o Rechazar (Coordinador)**
```
# Aprobar
PUT /api/v1/expedientes/1/aprobar

# Rechazar
PUT /api/v1/expedientes/1/rechazar
{
  "motivoRechazo": "Falta información del lugar del incidente"
}
```

### 8.3 Usuarios de Prueba

| Usuario | Contraseña | Rol | Email |
|---------|-----------|-----|-------|
| admin | admin123 | Administrador | admin@dicri.gt |
| jperez | coord123 | Coordinador | jperez@dicri.gt |
| mlopez | tecnico123 | Técnico | mlopez@dicri.gt |
| amartinez | tecnico123 | Técnico | amartinez@dicri.gt |

---

## 9. Seguridad

### 9.1 Medidas Implementadas

✅ **Autenticación:**
- JWT con expiración de 24 horas
- Contraseñas hasheadas con bcrypt (10 rounds)
- Validación de credenciales en BD

✅ **Autorización:**
- Control de acceso basado en roles (RBAC)
- Middleware de verificación de permisos
- Validación de propiedad de recursos

✅ **Protección de Datos:**
- Encriptación de contraseñas
- Tokens seguros con firma HMAC SHA256
- Validación de entrada en todos los endpoints

✅ **Seguridad HTTP:**
- Helmet.js para headers de seguridad
- CORS configurado con whitelist
- Rate limiting (pendiente implementar)

✅ **Auditoría:**
- Registro de todos los cambios de estado
- Trazabilidad de aprobaciones/rechazos
- Logs de autenticación

### 9.2 Mejores Prácticas

**Contraseñas:**
- Mínimo 8 caracteres
- Cambiar contraseñas por defecto en producción
- No reutilizar contraseñas

**Tokens:**
- No almacenar en cookies sin httpOnly
- Renovar antes de expiración
- Invalidar en logout

**Variables de Entorno:**
- No commitear archivos .env
- Usar secretos diferentes por ambiente
- Rotar JWT_SECRET periódicamente

---

## 10. Troubleshooting

### 10.1 Problemas Comunes

**Error: Puerto 1433 en uso**
```bash
# Verificar procesos
lsof -i :1433

# Detener SQL Server local
brew services stop mssql-server

# O usar puerto diferente en docker-compose.yml
ports:
  - "1434:1433"
```

**Error: Cannot connect to database**
```bash
# Verificar contenedor
docker ps | grep sqlserver

# Ver logs
docker logs dicri-sqlserver

# Reiniciar contenedor
docker restart dicri-sqlserver

# Verificar conexión
docker exec -it dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090 -Q "SELECT @@VERSION"
```

**Error: JWT token expired**
- Usuario debe hacer login nuevamente
- Implementar refresh tokens (mejora futura)

**Error: Login failed for user**
- Verificar credenciales en .env
- Verificar que la BD esté inicializada
- Ejecutar: `node backend/test-db-connection.js`

**Error: CORS policy blocked**
- Verificar CORS_ORIGIN en backend/.env
- Debe coincidir con URL del frontend
- En desarrollo: `http://localhost:3000`

### 10.2 Comandos de Diagnóstico

```bash
# Ver estado de servicios
docker-compose ps

# Logs en tiempo real
docker-compose logs -f

# Logs específicos
docker-compose logs backend
docker-compose logs sqlserver

# Reiniciar servicios
docker-compose restart

# Reconstruir desde cero
docker-compose down -v
docker-compose up --build -d

# Verificar BD
docker exec -it dicri-sqlserver bash
/opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P Cris1090
USE DICRI_DB;
GO
SELECT COUNT(*) FROM Usuarios;
GO
```

---

## 11. Mantenimiento

### 11.1 Backup de Base de Datos

**Automático con Makefile:**
```bash
make db-backup
```

**Manual:**
```sql
BACKUP DATABASE DICRI_DB
TO DISK = '/var/opt/mssql/backup/DICRI_DB.bak'
WITH FORMAT,
     MEDIANAME = 'DICRI_Backup',
     NAME = 'Full Backup of DICRI_DB';
```

**Copiar backup al host:**
```bash
docker cp dicri-sqlserver:/var/opt/mssql/backup/DICRI_DB.bak ./database/backup/
```

### 11.2 Restore de Base de Datos

```sql
USE master;
GO
ALTER DATABASE DICRI_DB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO
RESTORE DATABASE DICRI_DB
FROM DISK = '/var/opt/mssql/backup/DICRI_DB.bak'
WITH REPLACE;
GO
ALTER DATABASE DICRI_DB SET MULTI_USER;
GO
```

### 11.3 Actualización del Sistema

**1. Actualizar código:**
```bash
git pull origin main
```

**2. Actualizar dependencias:**
```bash
# Backend
cd backend && npm install

# Frontend
cd frontend && npm install
```

**3. Ejecutar migraciones de BD:**
```bash
# Si hay nuevos scripts SQL
docker exec -it dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090 -i /scripts/nueva_migracion.sql
```

**4. Reiniciar servicios:**
```bash
docker-compose restart
```

### 11.4 Monitoreo

**Métricas a monitorear:**
- Uso de CPU y memoria de contenedores
- Espacio en disco (especialmente BD)
- Tiempo de respuesta de API
- Errores en logs
- Conexiones activas a BD

**Comandos útiles:**
```bash
# Uso de recursos
docker stats

# Espacio en disco
docker system df

# Limpiar recursos no usados
docker system prune -a
```

---

## 12. Anexos

### 12.1 Estructura Completa de Archivos

```
Proyecto_DICRI/
├── database/
│   ├── 00_MAESTRO_instalacion_completa.sql
│   ├── 01_crear_base_datos.sql
│   ├── 02_crear_tablas.sql
│   ├── 03_datos_iniciales.sql
│   ├── 04_sp_usuarios.sql
│   ├── 05_sp_expedientes.sql
│   ├── 06_sp_indicios.sql
│   ├── 07_sp_revisiones.sql
│   ├── 08_sp_reportes.sql
│   ├── 09_datos_prueba.sql
│   ├── VERIFICAR_INSTALACION.sql
│   ├── INSTALACION_DOCKER.md
│   ├── README.md
│   └── backup/
│
├── backend/
│   ├── src/
│   │   ├── config/
│   │   │   ├── database.js
│   │   │   └── swagger.js
│   │   ├── controllers/
│   │   │   ├── authController.js
│   │   │   ├── expedientesController.js
│   │   │   ├── indiciosController.js
│   │   │   ├── reportesController.js
│   │   │   └── usuariosController.js
│   │   ├── services/
│   │   │   ├── authService.js
│   │   │   ├── expedientesService.js
│   │   │   ├── indiciosService.js
│   │   │   ├── reportesService.js
│   │   │   └── usuariosService.js
│   │   ├── routes/
│   │   │   ├── authRoutes.js
│   │   │   ├── expedientesRoutes.js
│   │   │   ├── indiciosRoutes.js
│   │   │   ├── reportesRoutes.js
│   │   │   └── usuariosRoutes.js
│   │   ├── middleware/
│   │   │   ├── auth.js
│   │   │   └── errorHandler.js
│   │   ├── server.js
│   │   └── server-production.js
│   ├── __tests__/
│   ├── logs/
│   ├── uploads/
│   ├── .env
│   ├── .env.example
│   ├── Dockerfile
│   ├── Dockerfile.dev
│   ├── package.json
│   ├── README.md
│   ├── TESTING.md
│   └── POSTMAN_README.md
│
├── frontend/
│   ├── src/
│   │   ├── pages/
│   │   │   ├── Login.jsx
│   │   │   ├── Login.css
│   │   │   ├── Dashboard.jsx
│   │   │   └── Dashboard.css
│   │   ├── services/
│   │   │   └── api.js
│   │   ├── App.jsx
│   │   ├── main.jsx
│   │   └── index.css
│   ├── Dockerfile
│   ├── Dockerfile.dev
│   ├── index.html
│   ├── nginx.conf
│   ├── package.json
│   └── vite.config.js
│
├── .env
├── .env.docker
├── .gitignore
├── docker-compose.yml
├── docker-compose.dev.yml
├── docker-start.sh
├── docker-stop.sh
├── Makefile
├── START.sh
├── start-servers.sh
├── README.md
├── README_DOCKER.md
├── DOCKER_DEPLOY.md
├── INICIO_SIMPLE.md
├── INICIAR_SERVIDORES.md
├── ESTRUCTURA_PROYECTO.md
└── MANUAL_TECNICO.md (este archivo)
```

### 12.2 Comandos Rápidos de Referencia

```bash
# Iniciar todo el sistema
make up
# o
./START.sh

# Detener todo
make down

# Ver logs
make logs

# Reiniciar servicios
make restart

# Backup de BD
make db-backup

# Inicializar BD
make db-init

# Ver estado
docker-compose ps

# Limpiar todo
make clean
```

### 12.3 URLs de Acceso Rápido

- **Frontend:** http://localhost:3000
- **Backend API:** http://localhost:5001
- **Swagger Docs:** http://localhost:5001/api-docs
- **Health Check:** http://localhost:5001/health

### 12.4 Contacto y Soporte

**Desarrollador:** Cristian Aguirre  
**Organización:** DICRI  
**Fecha de Documentación:** 23 de noviembre de 2025  
**Versión del Sistema:** 2.0.0

---

## 📊 Resumen Ejecutivo

| Métrica | Valor |
|---------|-------|
| **Progreso Total** | 80% |
| **Base de Datos** | 100% ✅ |
| **Backend API** | 100% ✅ |
| **Frontend** | 60% 🔄 |
| **Testing** | 20% ⏳ |
| **Endpoints API** | 25+ |
| **Stored Procedures** | 26 |
| **Tablas** | 5 |
| **Líneas de Código** | 6,000+ |
| **Tecnologías** | 15+ |

---

**FIN DEL MANUAL TÉCNICO**

*Este documento es propiedad de DICRI y está destinado para uso interno.*
