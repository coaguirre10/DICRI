# 🚀 DICRI - API Backend

Sistema de Gestión de Evidencias Digitales - API REST desarrollada con Node.js y Express.

## 📋 Descripción

API RESTful para la gestión de expedientes, indicios y usuarios del sistema DICRI (División de Investigación de Cibercrímenes). Implementa autenticación JWT, control de acceso basado en roles y documentación Swagger.

## ✅ Estado del Proyecto

### Completado
- ✅ Conexión a SQL Server 2022
- ✅ Sistema de autenticación JWT
- ✅ Endpoints de autenticación (login, logout, obtener usuario, cambiar contraseña)
- ✅ Hash de contraseñas con bcrypt
- ✅ Middleware de seguridad (Helmet, CORS)
- ✅ Documentación Swagger/OpenAPI 3.0
- ✅ Manejo centralizado de errores
- ✅ Logging con Morgan

### Pendiente
- ⏳ Endpoints de Expedientes (CRUD + workflow)
- ⏳ Endpoints de Indicios (CRUD)
- ⏳ Endpoints de Usuarios (CRUD - solo admin)
- ⏳ Endpoints de Reportes (métricas y estadísticas)
- ⏳ Pruebas unitarias con Jest
- ⏳ Colección de Postman

## 🛠️ Tecnologías

- **Node.js** 18.19.0
- **Express** 4.18.2
- **SQL Server** 2022 (mssql 10.0.1)
- **JWT** (jsonwebtoken 9.0.2)
- **bcrypt** (bcryptjs 2.4.3)
- **Swagger** (swagger-ui-express 5.0.0)
- **Jest** 29.7.0 (testing)

## 📦 Instalación

```bash
# Clonar repositorio
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend

# Instalar dependencias
npm install

# Configurar variables de entorno
cp .env.example .env
# Editar .env con tus credenciales
```

## ⚙️ Configuración

### Variables de Entorno (.env)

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

# API
API_PREFIX=/api/v1
```

## 🚀 Ejecución

```bash
# Modo desarrollo (con nodemon)
npm run dev

# Modo producción
npm start

# Ejecutar tests
npm test
```

## 🌐 Servidor Activo

El servidor está corriendo en: **http://localhost:5001**

### URLs Principales

- **API Base:** http://localhost:5001/api/v1
- **Swagger Docs:** http://localhost:5001/api-docs
- **Health Check:** http://localhost:5001/health

## 📚 Endpoints Disponibles

### Autenticación (`/api/v1/auth`)

#### POST /api/v1/auth/login
Iniciar sesión en el sistema.

**Request:**
```json
{
  "usuario": "admin",
  "contrasena": "admin123"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Login exitoso",
  "data": {
    "user": {
      "idUsuario": 1,
      "usuario": "admin",
      "nombre": "Administrador",
      "apellido": "Sistema",
      "email": "admin@dicri.gt",
      "idRol": 1,
      "nombreRol": "Administrador"
    },
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

#### GET /api/v1/auth/me
Obtener información del usuario actual (requiere autenticación).

**Headers:**
```
Authorization: Bearer <token>
```

**Response:**
```json
{
  "success": true,
  "data": {
    "idUsuario": 1,
    "usuario": "admin",
    "nombre": "Administrador",
    "apellido": "Sistema",
    "email": "admin@dicri.gt",
    "idRol": 1,
    "nombreRol": "Administrador",
    "activo": true,
    "fechaCreacion": "2025-11-23T01:41:15.593Z"
  }
}
```

#### POST /api/v1/auth/change-password
Cambiar contraseña del usuario actual (requiere autenticación).

**Headers:**
```
Authorization: Bearer <token>
```

**Request:**
```json
{
  "contrasenaActual": "admin123",
  "contrasenaNueva": "nuevaContrasena456"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Contraseña actualizada exitosamente"
}
```

#### POST /api/v1/auth/logout
Cerrar sesión (requiere autenticación).

**Headers:**
```
Authorization: Bearer <token>
```

**Response:**
```json
{
  "success": true,
  "message": "Logout exitoso"
}
```

## 🔑 Credenciales de Prueba

### Usuarios Disponibles

| Usuario       | Contraseña  | Rol            |
|---------------|-------------|----------------|
| admin         | admin123    | Administrador  |
| jperez        | coord123    | Coordinador    |
| mlopez        | tecnico123  | Técnico        |
| amartinez     | tecnico123  | Técnico        |
| pgonzalez     | tecnico123  | Técnico        |
| lfernandez    | tecnico123  | Técnico        |
| rsanchez      | coord123    | Coordinador    |

## 🧪 Pruebas con cURL

### Health Check
```bash
curl http://localhost:5001/health
```

### Login
```bash
curl -X POST http://localhost:5001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"usuario":"admin","contrasena":"admin123"}'
```

### Obtener Usuario Actual
```bash
# Primero hacer login y obtener el token
TOKEN="<tu_token_aqui>"

curl http://localhost:5001/api/v1/auth/me \
  -H "Authorization: Bearer $TOKEN"
```

## 📁 Estructura del Proyecto

```
backend/
├── src/
│   ├── config/
│   │   ├── database.js       # Configuración SQL Server
│   │   └── swagger.js        # Configuración OpenAPI
│   ├── controllers/
│   │   └── authController.js # Controlador de autenticación
│   ├── middleware/
│   │   ├── auth.js           # Middleware JWT
│   │   └── errorHandler.js   # Manejo de errores
│   ├── routes/
│   │   └── authRoutes.js     # Rutas de autenticación
│   ├── services/
│   │   └── authService.js    # Lógica de negocio
│   └── server.js             # Aplicación Express
├── tests/                    # Pruebas unitarias (pendiente)
├── .env                      # Variables de entorno
├── .env.example              # Template de variables
├── package.json              # Dependencias y scripts
└── README.md                 # Este archivo
```

## 🗄️ Base de Datos

### Tablas Principales
- **Roles** - Perfiles de usuario (Administrador, Coordinador, Técnico)
- **Usuarios** - Usuarios del sistema con autenticación
- **Expedientes** - Casos de investigación
- **Indicios** - Evidencias digitales asociadas a expedientes
- **HistorialRevisiones** - Auditoría de cambios de estado

### Stored Procedures
- `sp_AutenticarUsuario` - Autenticación de usuarios
- `sp_ConsultarUsuarios` - Consultar información de usuarios
- `sp_CambiarContrasenaUsuario` - Cambio de contraseña
- `sp_ConsultarExpedientes` - Listar expedientes
- `sp_ConsultarIndicios` - Listar indicios
- Y 25 stored procedures más...

## 🔒 Seguridad

- ✅ Contraseñas hasheadas con bcrypt (10 rounds)
- ✅ Autenticación JWT con expiración de 24 horas
- ✅ Headers de seguridad con Helmet
- ✅ CORS configurado para localhost:3000
- ✅ Validación de entrada en endpoints
- ✅ Manejo seguro de errores sin exponer detalles internos

## 📊 Scripts Disponibles

```bash
# Desarrollo
npm run dev          # Iniciar con nodemon (auto-reload)

# Producción
npm start            # Iniciar servidor

# Testing
npm test             # Ejecutar pruebas (pendiente)

# Utilidades
node list-procedures.js  # Listar stored procedures
node list-users.js       # Listar usuarios
node test-db-connection.js # Probar conexión a BD
```

## 🔧 Troubleshooting

### Error: Puerto 5001 en uso
```bash
# Matar proceso
pkill -f "node src/server.js"

# O cambiar puerto en .env
PORT=5002
```

### Error: Login failed for user 'sa'
Verificar credenciales en `.env` y que SQL Server esté corriendo:
```bash
docker ps
```

### Error: Could not find stored procedure
Verificar que los SPs existan en la BD:
```bash
node list-procedures.js
```

## 📝 Próximos Pasos

1. **Implementar Endpoints de Expedientes**
   - GET /api/v1/expedientes (listar con paginación)
   - POST /api/v1/expedientes (crear)
   - GET /api/v1/expedientes/:id (detalle)
   - PUT /api/v1/expedientes/:id (actualizar)
   - DELETE /api/v1/expedientes/:id (eliminar)
   - PUT /api/v1/expedientes/:id/enviar-revision
   - PUT /api/v1/expedientes/:id/aprobar
   - PUT /api/v1/expedientes/:id/rechazar

2. **Implementar Endpoints de Indicios**
   - CRUD completo similar a expedientes

3. **Implementar Endpoints de Reportes**
   - Dashboard de métricas
   - Estadísticas por estado
   - Reportes por fecha

4. **Pruebas Unitarias**
   - Configurar Jest
   - Tests para servicios
   - Tests para controllers
   - Coverage mínimo 70%

5. **Colección de Postman**
   - Exportar todos los endpoints
   - Variables de entorno
   - Scripts de prueba

## 👥 Autores

- **Cristian Aguirre** - Desarrollo Backend

## 📄 Licencia

Este proyecto es para uso interno de DICRI.

---

**Última actualización:** 23 de noviembre de 2025
**Versión:** 1.0.0
**Estado:** ✅ Servidor funcionando - Autenticación implementada
