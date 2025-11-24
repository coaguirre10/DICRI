# 📁 Estructura del Proyecto DICRI

> **Última actualización:** 23 de noviembre de 2025  
> **Estado:** Proyecto limpio y organizado

---

## 📂 Estructura de Directorios

```
Proyecto_DICRI/
│
├── 📄 README.md                    # Documentación principal
├── 📄 INICIAR_SERVIDORES.md       # Guía de inicio
├── 📄 INICIO_SIMPLE.md            # Guía simplificada
├── 📄 START.sh                    # Script de inicio
├── 📄 start-servers.sh            # Script alternativo
│
├── 📁 backend/                    # Backend API
│   ├── 📄 package.json
│   ├── 📄 .env                    # Variables de entorno (no en git)
│   ├── 📄 .env.example            # Plantilla de variables
│   │
│   ├── 🚀 SERVIDORES:
│   │   ├── server-swagger-completo.cjs    # Servidor con Swagger (Testing)
│   │   └── src/server.js                  # Servidor con BD (Producción)
│   │
│   ├── 📁 src/                    # Código fuente
│   │   ├── 📁 config/             # Configuración (BD, JWT)
│   │   ├── 📁 controllers/        # Controladores de lógica
│   │   ├── 📁 routes/             # Rutas de la API
│   │   ├── 📁 middleware/         # Auth, validación, errores
│   │   ├── 📁 services/           # Servicios de BD
│   │   └── 📁 utils/              # Funciones auxiliares
│   │
│   ├── 🧪 TESTING:
│   │   ├── __tests__/api.test.cjs # 14 pruebas unitarias (Jest)
│   │   ├── jest.config.cjs        # Configuración Jest
│   │   └── test-curl.sh           # Script pruebas cURL
│   │
│   ├── 📚 DOCUMENTACIÓN:
│   │   ├── README.md
│   │   ├── README_TESTING.md      # Guía de testing
│   │   ├── TESTING.md             # Documentación técnica
│   │   ├── RESULTADOS_TESTING.md  # Reporte de resultados
│   │   └── POSTMAN_README.md
│   │
│   └── 📮 POSTMAN:
│       ├── DICRI_Backend.postman_collection.json      # 35+ endpoints
│       └── DICRI_Environment.postman_environment.json # Variables
│
├── 📁 frontend/                   # Frontend React
│   ├── 📄 package.json
│   ├── 📄 vite.config.js
│   ├── 📄 index.html
│   │
│   └── 📁 src/
│       ├── 📄 main.jsx            # Punto de entrada
│       ├── 📄 App.jsx             # Componente raíz
│       ├── 📄 index.css           # Estilos globales
│       │
│       ├── 📁 pages/
│       │   ├── Login.jsx
│       │   ├── Login.css
│       │   ├── Dashboard.jsx
│       │   └── Dashboard.css
│       │
│       └── 📁 services/
│           └── api.js             # Cliente API
│
└── 📁 database/                   # Scripts SQL Server
    └── (scripts de BD)
```

---

## 🚀 Servidores Disponibles

### 1️⃣ Servidor con Swagger (Recomendado para Testing)

**Archivo:** `backend/server-swagger-completo.cjs`

**Características:**
- ✅ Documentación Swagger UI completa
- ✅ 35+ endpoints documentados
- ✅ Mock data para pruebas
- ✅ No requiere base de datos
- ✅ Listo para usar inmediatamente

**Iniciar:**
```bash
cd backend
node server-swagger-completo.cjs
```

**URLs:**
- API: http://localhost:5001
- Swagger UI: http://localhost:5001/api-docs
- Health: http://localhost:5001/health

**Usuarios de prueba:**
- admin / admin123 (Administrador)
- investigador / inv123 (Coordinador)
- perito / perito123 (Técnico)

---

### 2️⃣ Servidor con Base de Datos (Producción)

**Archivo:** `backend/src/server.js`

**Características:**
- ✅ Conexión SQL Server
- ✅ Procedimientos almacenados
- ✅ Autenticación JWT real
- ✅ Validaciones completas
- ⚠️ Requiere BD configurada

**Iniciar:**
```bash
cd backend
node src/server.js
```

**Requiere:**
- SQL Server configurado
- Variables en `.env`:
  ```
  DB_SERVER=tu-servidor
  DB_DATABASE=DICRI_DB
  DB_USER=tu-usuario
  DB_PASSWORD=tu-password
  JWT_SECRET=tu-secreto
  ```

---

## 📊 Endpoints Disponibles

### Autenticación (4 endpoints)
- `POST /api/v1/auth/login` - Iniciar sesión
- `GET /api/v1/auth/me` - Usuario actual
- `PUT /api/v1/auth/change-password` - Cambiar contraseña
- `POST /api/v1/auth/logout` - Cerrar sesión

### Expedientes (10 endpoints)
- `GET /api/v1/expedientes` - Listar
- `GET /api/v1/expedientes/:id` - Obtener por ID
- `POST /api/v1/expedientes` - Crear
- `PUT /api/v1/expedientes/:id` - Actualizar
- `DELETE /api/v1/expedientes/:id` - Eliminar
- `GET /api/v1/expedientes/buscar` - Buscar
- `GET /api/v1/expedientes/filtrar/estado` - Filtrar
- `PUT /api/v1/expedientes/:id/enviar-revision` - Enviar a revisión
- `PUT /api/v1/expedientes/:id/aprobar` - Aprobar
- `PUT /api/v1/expedientes/:id/rechazar` - Rechazar

### Indicios (6 endpoints)
- `GET /api/v1/indicios` - Listar
- `GET /api/v1/indicios/:id` - Obtener por ID
- `POST /api/v1/indicios` - Crear
- `PUT /api/v1/indicios/:id` - Actualizar
- `DELETE /api/v1/indicios/:id` - Eliminar
- `GET /api/v1/indicios/expediente/:id` - Por expediente

### Usuarios (5 endpoints) - Solo Admin
- `GET /api/v1/usuarios` - Listar
- `GET /api/v1/usuarios/:id` - Obtener por ID
- `POST /api/v1/usuarios` - Crear
- `PUT /api/v1/usuarios/:id` - Actualizar
- `DELETE /api/v1/usuarios/:id` - Eliminar

### Reportes (6 endpoints)
- `GET /api/v1/reportes/dashboard` - Métricas generales
- `GET /api/v1/reportes/expedientes-por-estado` - Por estado
- `GET /api/v1/reportes/expedientes-por-tipo` - Por tipo delito
- `GET /api/v1/reportes/resumen-mensual` - Resumen mensual
- `GET /api/v1/reportes/tiempos-revision` - Tiempos
- `GET /api/v1/reportes/actividad-usuarios` - Actividad

---

## 🧪 Testing

### Pruebas Unitarias (Jest)
```bash
cd backend
npm test
```

**Resultados:**
- ✅ 14 pruebas pasadas (100%)
- ✅ Cobertura: 77.5%

### Pruebas con cURL
```bash
cd backend
bash test-curl.sh
```

### Pruebas con Postman
1. Importar: `DICRI_Backend.postman_collection.json`
2. Importar variables: `DICRI_Environment.postman_environment.json`
3. Ejecutar colección

---

## 📚 Documentación

### Backend
- `README.md` - Documentación principal
- `README_TESTING.md` - Guía de testing
- `TESTING.md` - Documentación técnica testing
- `RESULTADOS_TESTING.md` - Reporte de resultados
- `POSTMAN_README.md` - Guía Postman

### Frontend
- Pure React (sin framework adicional)
- CSS puro (sin Tailwind)
- React Router para navegación
- Axios para peticiones HTTP

---

## 🗂️ Archivos de Configuración

### Backend
- `package.json` - Dependencias y scripts
- `.env` - Variables de entorno (no en git)
- `.env.example` - Plantilla de variables
- `jest.config.cjs` - Configuración Jest

### Frontend
- `package.json` - Dependencias React
- `vite.config.js` - Configuración Vite

---

## 🔧 Scripts Disponibles

### Backend
```bash
npm start          # Iniciar servidor (producción)
npm run dev        # Iniciar con nodemon
npm test           # Ejecutar pruebas
npm test -- --coverage  # Con cobertura
```

### Frontend
```bash
npm run dev        # Servidor desarrollo (Vite)
npm run build      # Build producción
npm run preview    # Preview build
```

---

## 🎯 Próximos Pasos

1. ✅ Backend con Swagger completo
2. ✅ Testing unitario implementado
3. ✅ Documentación Postman lista
4. ⏳ Conectar frontend con backend
5. ⏳ Integrar con SQL Server
6. ⏳ Deployment

---

## 📝 Notas Importantes

- **Servidor Swagger** es para testing y desarrollo
- **Servidor BD** requiere configuración adicional
- Frontend tiene problemas con Vite (requiere ejecución manual)
- Todas las pruebas unitarias pasando
- Documentación completa en Swagger UI

---

**Mantenido por:** DICRI Team  
**Última limpieza:** 23 de noviembre de 2025
