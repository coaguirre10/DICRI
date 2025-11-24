# 🔍 Sistema de Gestión de Evidencias DICRI

Sistema integral para el registro, control y seguimiento de expedientes e indicios de la Dirección de Investigación Criminal (DICRI).

## 📋 Descripción del Proyecto

La DICRI enfrenta desafíos relacionados con el registro y control de los indicios recolectados en escena, así como la automatización de reportes y la mejora en la eficiencia operativa. Este sistema permite:

- ✅ Registro de expedientes DICRI con datos generales
- ✅ Registro de indicios dentro de cada expediente
- ✅ Flujo de revisión y aprobación por coordinadores
- ✅ Gestión de rechazos con justificación
- ✅ Generación de reportes y estadísticas
- ✅ Interfaz intuitiva y segura con control de acceso por roles

## 🏗️ Arquitectura del Sistema

```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│                 │      │                 │      │                 │
│  React Frontend │◄────►│  Node.js API    │◄────►│  SQL Server     │
│                 │      │  + Express      │      │  Database       │
└─────────────────┘      └─────────────────┘      └─────────────────┘
                                                    
        ↓                         ↓                         ↓
   UI/UX Layer            Business Logic            Data Layer
```

## 📁 Estructura del Proyecto

```
Proyecto_DICRI/
├── database/                          # ✅ Base de datos SQL Server (COMPLETADO)
│   ├── 00_MAESTRO_instalacion_completa.sql
│   ├── 01_crear_base_datos.sql
│   ├── 02_crear_tablas.sql
│   ├── 03_datos_iniciales.sql
│   ├── 04_sp_usuarios.sql (26 stored procedures)
│   ├── 05_sp_expedientes.sql
│   ├── 06_sp_indicios.sql
│   ├── 07_sp_revisiones.sql
│   ├── 08_sp_reportes.sql
│   ├── 09_datos_prueba.sql
│   ├── INSTALACION_DOCKER.md
│   ├── VERIFICAR_INSTALACION.sql
│   ├── README.md
│   └── backup/ (backups automáticos)
│
├── backend/                           # ✅ API REST (COMPLETADO 90%)
│   ├── src/
│   │   ├── config/
│   │   │   ├── database.js (conexión SQL Server)
│   │   │   └── swagger.js (documentación OpenAPI)
│   │   ├── controllers/
│   │   │   ├── authController.js ✅
│   │   │   ├── expedientesController.js ✅
│   │   │   ├── indiciosController.js ✅
│   │   │   ├── reportesController.js ✅
│   │   │   └── usuariosController.js ✅
│   │   ├── services/
│   │   │   ├── authService.js ✅
│   │   │   ├── expedientesService.js ✅
│   │   │   ├── indiciosService.js ✅
│   │   │   ├── reportesService.js ✅
│   │   │   └── usuariosService.js ✅
│   │   ├── routes/
│   │   │   ├── authRoutes.js ✅
│   │   │   ├── expedientesRoutes.js ✅
│   │   │   ├── indiciosRoutes.js ✅
│   │   │   ├── reportesRoutes.js ✅
│   │   │   └── usuariosRoutes.js ✅
│   │   ├── middleware/
│   │   │   ├── auth.js (JWT + roles)
│   │   │   └── errorHandler.js
│   │   ├── server.js
│   │   └── server-production.js
│   ├── __tests__/ (configurado)
│   ├── uploads/ (almacenamiento archivos)
│   ├── logs/ (logs del servidor)
│   ├── Dockerfile + Dockerfile.dev
│   ├── package.json
│   ├── README.md
│   ├── TESTING.md
│   └── POSTMAN_README.md
│
├── frontend/                          # 🔄 React App (EN DESARROLLO)
│   ├── src/
│   │   ├── pages/
│   │   │   ├── Login.jsx ✅
│   │   │   └── Dashboard.jsx ✅
│   │   ├── services/
│   │   │   └── api.js (axios configurado)
│   │   ├── App.jsx
│   │   ├── main.jsx
│   │   └── index.css (Tailwind CSS)
│   ├── Dockerfile + Dockerfile.dev
│   ├── nginx.conf
│   ├── package.json
│   ├── vite.config.js
│   └── index.html
│
├── docker/                            # ✅ Docker (COMPLETADO)
│   ├── docker-compose.yml
│   ├── docker-compose.dev.yml
│   ├── docker-start.sh
│   ├── docker-stop.sh
│   └── README_DOCKER.md
│
├── Makefile                           # ✅ Comandos automatizados
├── START.sh                           # ✅ Inicio rápido
├── start-servers.sh                   # ✅ Iniciar todos los servicios
├── DOCKER_DEPLOY.md                   # Guía de despliegue
├── INICIO_SIMPLE.md                   # Guía inicio rápido
├── INICIAR_SERVIDORES.md             # Documentación servidores
├── ESTRUCTURA_PROYECTO.md            # Estructura detallada
└── README.md                          # Este archivo
```

## 🎯 Roles de Usuario

### 1️⃣ Administrador
- Gestión completa de usuarios
- Acceso a todos los módulos
- Configuración del sistema

### 2️⃣ Coordinador
- Revisión de expedientes
- Aprobación/rechazo de registros
- Generación de reportes

### 3️⃣ Técnico
- Registro de expedientes
- Registro de indicios
- Consulta de expedientes propios

## 🔄 Flujo de Trabajo

```mermaid
graph TD
    A[Técnico crea expediente] -->|Estado: Borrador| B[Registra indicios]
    B --> C{¿Completo?}
    C -->|No| B
    C -->|Sí| D[Envía a revisión]
    D -->|Estado: En Revisión| E[Coordinador revisa]
    E --> F{¿Aprueba?}
    F -->|Sí| G[Estado: Aprobado]
    F -->|No| H[Estado: Rechazado]
    H -->|Con justificación| I[Técnico corrige]
    I --> D
```

## 🚀 Instalación Rápida

### Prerrequisitos

- **Docker Desktop** (requerido para BD)
- **Node.js 18+** (para backend y frontend)
- **Azure Data Studio** o **SQL Server Management Studio** (para administrar BD)

### Opción 1: Inicio Completo con Docker 🐳

```bash
# Clonar proyecto
cd Proyecto_DICRI

# Iniciar todo el stack (BD + Backend + Frontend)
make up

# O usar el script de inicio
./START.sh
```

**URLs después del inicio:**
- Frontend: http://localhost:3000
- Backend API: http://localhost:5001
- Swagger Docs: http://localhost:5001/api-docs
- SQL Server: localhost:1433

### Opción 2: Inicio Manual por Componentes

#### 1️⃣ Base de Datos (SQL Server)

```bash
# Levantar SQL Server en Docker
cd database
docker-compose up -d

# Ejecutar scripts de instalación
# Ver guía completa en: database/INSTALACION_DOCKER.md

# O ejecutar script maestro
# En Azure Data Studio: 00_MAESTRO_instalacion_completa.sql
```

#### 2️⃣ Backend (API REST) ✅

```bash
cd backend

# Instalar dependencias
npm install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con credenciales de BD

# Iniciar en modo desarrollo
npm run dev

# El servidor estará en http://localhost:5001
```

#### 3️⃣ Frontend (React App) 🔄

```