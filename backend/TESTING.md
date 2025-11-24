# DICRI API - Documentación de Testing

## 📋 Resumen

Sistema de pruebas y documentación para la API REST del DICRI (Sistema de Gestión de Evidencias).

## 🚀 Iniciar el Servidor

### Opción 1: Servidor Express con Swagger (Recomendado para testing)

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
node server-express.cjs
```

**Endpoints disponibles:**
- Servidor: http://localhost:5001
- Documentación Swagger: http://localhost:5001/api-docs
- Health Check: http://localhost:5001/health

### Opción 2: Servidor Minimal

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
node minimal-server.cjs
```

## 📊 Swagger UI

Una vez iniciado el servidor Express, accede a la documentación interactiva:

**http://localhost:5001/api-docs**

Desde Swagger puedes:
- Ver todos los endpoints disponibles
- Probar cada endpoint directamente desde el navegador
- Ver la estructura de requests y responses
- Ejecutar pruebas sin necesidad de Postman

## 🧪 Pruebas Unitarias con Jest

### Ejecutar todas las pruebas

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
npm test
```

### Ejecutar con coverage

```bash
npm test -- --coverage
```

### Ver detalles de las pruebas

Las pruebas están en: `/Users/caguirre/Desktop/Proyecto_DICRI/backend/__tests__/api.test.cjs`

**Cobertura de pruebas:**
- ✅ Health check endpoint
- ✅ Login con usuario admin
- ✅ Login con usuario investigador
- ✅ Validación de credenciales incorrectas
- ✅ Validación de campos requeridos
- ✅ Listado de expedientes
- ✅ Validación de estructura de expedientes
- ✅ Listado de indicios
- ✅ Validación de estructura de indicios
- ✅ Manejo de rutas no encontradas (404)

## 📮 Pruebas con Postman

### Importar colección

1. Abre Postman
2. Click en "Import"
3. Selecciona el archivo: `/Users/caguirre/Desktop/Proyecto_DICRI/backend/DICRI-API.postman_collection.json`

### Endpoints incluidos

**1. Health Check**
```
GET http://localhost:5001/health
```

**2. Login - Admin**
```
POST http://localhost:5001/api/v1/auth/login
Body: { "usuario": "admin", "contrasena": "admin123" }
```

**3. Login - Investigador**
```
POST http://localhost:5001/api/v1/auth/login
Body: { "usuario": "investigador", "contrasena": "inv123" }
```

**4. Login - Perito**
```
POST http://localhost:5001/api/v1/auth/login
Body: { "usuario": "perito", "contrasena": "perito123" }
```

**5. Listar Expedientes**
```
GET http://localhost:5001/api/v1/expedientes
```

**6. Listar Indicios**
```
GET http://localhost:5001/api/v1/indicios
```

## 👥 Usuarios de Prueba

| Usuario | Contraseña | Rol |
|---------|-----------|-----|
| admin | admin123 | Administrador |
| investigador | inv123 | Investigador |
| perito | perito123 | Perito |

## 🔍 Pruebas Manuales con cURL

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

### Listar Expedientes
```bash
curl http://localhost:5001/api/v1/expedientes
```

### Listar Indicios
```bash
curl http://localhost:5001/api/v1/indicios
```

## 📁 Estructura de Archivos

```
backend/
├── server-express.cjs          # Servidor Express con Swagger
├── minimal-server.cjs          # Servidor HTTP nativo simple
├── jest.config.cjs             # Configuración de Jest
├── __tests__/
│   └── api.test.cjs           # Pruebas unitarias
├── DICRI-API.postman_collection.json  # Colección Postman
└── TESTING.md                  # Esta documentación
```

## ✅ Checklist de Testing

- [ ] Iniciar servidor Express
- [ ] Verificar Swagger en http://localhost:5001/api-docs
- [ ] Ejecutar pruebas con `npm test`
- [ ] Verificar coverage > 80%
- [ ] Importar colección en Postman
- [ ] Probar todos los endpoints desde Postman
- [ ] Verificar respuestas correctas (200, 401, 404)
- [ ] Probar con usuarios diferentes
- [ ] Documentar resultados

## 📈 Resultados Esperados

### Jest Tests
```
PASS  __tests__/api.test.cjs
  DICRI API - Tests de Endpoints
    GET /health
      ✓ debería retornar status ok
    POST /api/v1/auth/login
      ✓ debería autenticar usuario admin correctamente
      ✓ debería autenticar usuario investigador correctamente
      ✓ debería rechazar credenciales incorrectas
      ✓ debería rechazar usuario inexistente
      ✓ debería validar campos requeridos
      ✓ debería validar body vacío
    GET /api/v1/expedientes
      ✓ debería retornar lista de expedientes
      ✓ debería retornar expedientes con estructura correcta
      ✓ debería retornar al menos 3 expedientes de prueba
    GET /api/v1/indicios
      ✓ debería retornar lista de indicios
      ✓ debería retornar indicios con estructura correcta
      ✓ debería retornar indicios con códigos únicos
    Rutas no existentes
      ✓ debería retornar 404 para rutas inexistentes

Tests:       14 passed, 14 total
```

## 🐛 Troubleshooting

### Puerto ocupado
```bash
lsof -ti:5001 | xargs kill -9
```

### Reinstalar dependencias
```bash
rm -rf node_modules
npm install --legacy-peer-deps
```

### Limpiar cache de Jest
```bash
npx jest --clearCache
```
