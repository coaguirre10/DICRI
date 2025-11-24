# 🧪 Testing del Backend - Sistema DICRI

## 📋 Contenido

Este directorio contiene todas las herramientas y documentación para realizar pruebas del backend de DICRI.

## 🚀 Inicio Rápido

### 1. Iniciar el Servidor

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
node server-express.cjs
```

El servidor iniciará en: **http://localhost:5001**

### 2. Acceder a Swagger UI

Abre en tu navegador: **http://localhost:5001/api-docs**

Desde ahí puedes:
- Ver todos los endpoints documentados
- Probar cada endpoint interactivamente
- Ver ejemplos de request/response

### 3. Ejecutar Pruebas Unitarias

```bash
npm test
```

Resultado esperado: **14 pruebas pasadas (100%)**

### 4. Ejecutar Pruebas con cURL

```bash
bash test-curl.sh
```

## 📁 Archivos Importantes

| Archivo | Descripción |
|---------|-------------|
| `server-express.cjs` | Servidor Express con endpoints y Swagger |
| `__tests__/api.test.cjs` | 14 pruebas unitarias con Jest + Supertest |
| `jest.config.cjs` | Configuración de Jest |
| `test-curl.sh` | Script de pruebas automatizadas con cURL |
| `DICRI-API.postman_collection.json` | Colección de Postman para importar |
| `TESTING.md` | Documentación detallada de testing |
| `RESULTADOS_TESTING.md` | Reporte de resultados ✅ |

## 🧪 Métodos de Testing

### 1️⃣ Swagger UI (Recomendado - Más Fácil)

**Ventajas:**
- ✅ Interfaz visual intuitiva
- ✅ No requiere instalar nada
- ✅ Documentación completa
- ✅ Ejecutar pruebas con un click

**Cómo usar:**
1. Iniciar servidor: `node server-express.cjs`
2. Abrir: http://localhost:5001/api-docs
3. Expandir un endpoint (ej: POST /api/v1/auth/login)
4. Click en "Try it out"
5. Modificar el body si es necesario
6. Click en "Execute"
7. Ver respuesta

### 2️⃣ Pruebas Unitarias con Jest

**Ventajas:**
- ✅ Automatizadas
- ✅ Cobertura de código
- ✅ Integración continua
- ✅ Reportes detallados

**Cómo usar:**
```bash
# Ejecutar todas las pruebas
npm test

# Con cobertura
npm test -- --coverage

# En modo watch (desarrollo)
npm test -- --watch
```

### 3️⃣ Postman

**Ventajas:**
- ✅ Interfaz profesional
- ✅ Colecciones reutilizables
- ✅ Tests automatizados
- ✅ Variables de entorno

**Cómo usar:**
1. Abrir Postman
2. Click en "Import"
3. Seleccionar `DICRI-API.postman_collection.json`
4. Ejecutar los requests

### 4️⃣ Script cURL

**Ventajas:**
- ✅ No requiere instalación extra
- ✅ Rápido
- ✅ Desde la terminal

**Cómo usar:**
```bash
bash test-curl.sh
```

## 🎯 Endpoints Disponibles

### Health Check
```bash
GET http://localhost:5001/health
```

### Autenticación
```bash
POST http://localhost:5001/api/v1/auth/login
Content-Type: application/json

{
  "usuario": "admin",
  "contrasena": "admin123"
}
```

### Expedientes
```bash
GET http://localhost:5001/api/v1/expedientes
```

### Indicios
```bash
GET http://localhost:5001/api/v1/indicios
```

## 👥 Usuarios de Prueba

| Usuario | Contraseña | Rol |
|---------|-----------|-----|
| `admin` | `admin123` | Administrador |
| `investigador` | `inv123` | Investigador |
| `perito` | `perito123` | Perito |

## ✅ Resultados de Testing

Ver archivo: **`RESULTADOS_TESTING.md`**

**Resumen:**
- ✅ 14/14 pruebas pasadas (100%)
- ✅ Cobertura de código: 77.5%
- ✅ Todos los endpoints funcionando
- ✅ Validaciones correctas
- ✅ Manejo de errores adecuado

## 📊 Ejemplos de Uso

### Ejemplo 1: Login Exitoso
```bash
curl -X POST http://localhost:5001/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"usuario":"admin","contrasena":"admin123"}'
```

**Respuesta:**
```json
{
  "success": true,
  "data": {
    "token": "jwt-token-1234567890",
    "user": {
      "id": 1,
      "usuario": "admin",
      "nombre": "Administrador",
      "rol": "Administrador"
    }
  }
}
```

### Ejemplo 2: Listar Expedientes
```bash
curl http://localhost:5001/api/v1/expedientes
```

**Respuesta:**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "numeroExpediente": "EXP-2024-001",
      "titulo": "Investigación Caso Alpha",
      "estado": "En revisión",
      "fechaRegistro": "2024-01-15T10:30:00Z"
    },
    ...
  ]
}
```

## 🐛 Troubleshooting

### Puerto 5001 ocupado
```bash
lsof -ti:5001 | xargs kill -9
```

### Reinstalar dependencias
```bash
rm -rf node_modules
npm install
```

### Limpiar cache de Jest
```bash
npx jest --clearCache
```

## 📚 Documentación Adicional

- **Swagger UI:** http://localhost:5001/api-docs (cuando el servidor esté corriendo)
- **Testing Detallado:** Ver `TESTING.md`
- **Resultados:** Ver `RESULTADOS_TESTING.md`

## 🎓 Próximos Pasos

1. ✅ **Testing completado** - Backend probado y funcionando
2. 🔄 Conectar con SQL Server real
3. 🔐 Implementar JWT real
4. 📊 Agregar más endpoints (crear, actualizar, eliminar)
5. 🧪 Pruebas de integración con base de datos
6. ⚡ Pruebas de rendimiento

---

**Última actualización:** 23 de noviembre de 2025  
**Estado:** ✅ Testing Completado - Backend Operacional
