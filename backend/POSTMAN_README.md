# Colección de Postman - DICRI Backend API

## 📋 Descripción

Colección completa de Postman para probar todos los endpoints del sistema de gestión de evidencias del DICRI. Incluye **30 endpoints** organizados en 5 módulos principales.

## 📦 Archivos Incluidos

- `DICRI_Backend.postman_collection.json` - Colección con todos los endpoints
- `DICRI_Environment.postman_environment.json` - Variables de entorno

## 🚀 Importar en Postman

### Paso 1: Importar la Colección

1. Abre Postman
2. Click en **Import** (botón superior izquierdo)
3. Arrastra el archivo `DICRI_Backend.postman_collection.json` o selecciónalo
4. Click en **Import**

### Paso 2: Importar el Entorno

1. Click en **Import** nuevamente
2. Arrastra el archivo `DICRI_Environment.postman_environment.json`
3. Click en **Import**
4. Selecciona el entorno "DICRI - Desarrollo" en el selector de entornos (esquina superior derecha)

## 🔑 Autenticación

### Flujo de Autenticación Automática

La colección está configurada para guardar automáticamente el token JWT cuando haces login:

1. **Ir a la carpeta "01 - Autenticación"**
2. **Ejecutar el request "Login"**
3. El token se guarda automáticamente en la variable `{{token}}`
4. Todos los demás endpoints usarán este token automáticamente

### Usuarios de Prueba

```json
// Administrador
{
  "usuario": "admin",
  "contrasena": "admin123"
}

// Coordinador
{
  "usuario": "jperez",
  "contrasena": "coord123"
}

// Técnico
{
  "usuario": "mlopez",
  "contrasena": "tecnico123"
}
```

## 📂 Estructura de la Colección

### 1️⃣ Autenticación (4 endpoints)
- ✅ Login
- ✅ Obtener Usuario Actual
- ✅ Cambiar Contraseña
- ✅ Logout

### 2️⃣ Expedientes (9 endpoints)
- ✅ Listar Expedientes
- ✅ Obtener Expediente por ID
- ✅ Crear Expediente
- ✅ Actualizar Expediente
- ✅ Eliminar Expediente
- ✅ Buscar Expedientes
- ✅ Filtrar por Estado
- ✅ Enviar a Revisión
- ✅ Aprobar Expediente
- ✅ Rechazar Expediente

### 3️⃣ Indicios (6 endpoints)
- ✅ Listar Indicios
- ✅ Obtener Indicio por ID
- ✅ Crear Indicio
- ✅ Actualizar Indicio
- ✅ Eliminar Indicio
- ✅ Indicios por Expediente

### 4️⃣ Usuarios (5 endpoints)
- ✅ Listar Usuarios (Solo Admin)
- ✅ Obtener Usuario por ID (Solo Admin)
- ✅ Crear Usuario (Solo Admin)
- ✅ Actualizar Usuario (Solo Admin)
- ✅ Eliminar Usuario (Solo Admin)

### 5️⃣ Reportes (6 endpoints)
- ✅ Dashboard General
- ✅ Expedientes por Estado
- ✅ Expedientes por Tipo de Delito
- ✅ Resumen Mensual
- ✅ Tiempos de Revisión
- ✅ Actividad por Usuario

### ⚕️ Health Check (1 endpoint)
- ✅ Verificar Estado del Servidor

## 🧪 Pruebas Automatizadas

Cada endpoint incluye tests automáticos que verifican:

- ✅ Código de estado HTTP correcto
- ✅ Estructura de respuesta válida
- ✅ Datos esperados en la respuesta

Los tests se ejecutan automáticamente después de cada request.

## 🔄 Flujo de Trabajo Completo

### Escenario 1: Crear y Aprobar Expediente

1. **Login como Técnico** (`mlopez`)
   - Ejecutar: `01 - Autenticación > Login`
   - Cambiar credenciales a técnico

2. **Crear Expediente**
   - Ejecutar: `02 - Expedientes > Crear Expediente`
   - Se guarda automáticamente el ID en `{{lastExpedienteId}}`

3. **Agregar Indicio al Expediente**
   - Ejecutar: `03 - Indicios > Crear Indicio`
   - Verificar que `idExpediente` coincida con el expediente creado

4. **Enviar a Revisión**
   - Ejecutar: `02 - Expedientes > Enviar a Revisión`
   - El expediente pasa a estado "En Revisión"

5. **Login como Coordinador** (`jperez`)
   - Ejecutar: `01 - Autenticación > Login`
   - Cambiar credenciales a coordinador

6. **Aprobar Expediente**
   - Ejecutar: `02 - Expedientes > Aprobar Expediente`
   - Agregar comentarios de aprobación

7. **Verificar Estado Final**
   - Ejecutar: `02 - Expedientes > Obtener Expediente por ID`
   - Verificar que el estado sea "Aprobado"

### Escenario 2: Rechazar Expediente

Seguir los pasos 1-5 del Escenario 1, luego:

6. **Rechazar Expediente**
   - Ejecutar: `02 - Expedientes > Rechazar Expediente`
   - **Los comentarios son obligatorios**

7. **Verificar Rechazo**
   - El estado cambia a "Rechazado"
   - Los comentarios se guardan en el campo Observaciones

## 🔐 Permisos por Rol

### Administrador
- ✅ Todos los endpoints
- ✅ Gestión completa de usuarios
- ✅ Acceso a todos los reportes

### Coordinador
- ✅ Ver todos los expedientes e indicios
- ✅ Aprobar/Rechazar expedientes
- ✅ Acceso a todos los reportes
- ❌ Gestión de usuarios

### Técnico
- ✅ Ver solo sus propios expedientes
- ✅ Crear y editar sus expedientes
- ✅ Agregar indicios
- ✅ Enviar expedientes a revisión
- ❌ Aprobar/Rechazar expedientes
- ❌ Reportes
- ❌ Gestión de usuarios

## 📊 Variables Automáticas

La colección gestiona automáticamente estas variables:

| Variable | Descripción | Se Actualiza En |
|----------|-------------|-----------------|
| `token` | Token JWT de autenticación | Login |
| `idUsuario` | ID del usuario actual | Login |
| `nombreRol` | Rol del usuario | Login |
| `lastExpedienteId` | ID del último expediente creado | Crear Expediente |
| `lastIndicioId` | ID del último indicio creado | Crear Indicio |
| `lastUsuarioId` | ID del último usuario creado | Crear Usuario |

## 🎯 Ejemplos de Uso

### Crear Expediente Completo

```json
POST {{base_url}}/expedientes
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "numeroExpediente": "DICRI-2025-001",
  "titulo": "Caso de Fraude Bancario",
  "descripcion": "Investigación de fraude en entidad bancaria",
  "fechaIncidente": "2025-11-20",
  "lugarIncidente": "Ciudad de Guatemala, Zona 10",
  "tipoDelito": "Fraude",
  "observaciones": "Se requiere análisis forense digital"
}
```

### Crear Indicio

```json
POST {{base_url}}/indicios
Authorization: Bearer {{token}}
Content-Type: application/json

{
  "descripcion": "Laptop Dell con información financiera",
  "tipoIndicio": "Evidencia Digital",
  "ubicacionHallazgo": "Oficina del sospechoso",
  "fechaHallazgo": "2025-11-22",
  "idExpediente": 1,
  "observaciones": "Requiere análisis forense de disco duro"
}
```

### Buscar Expedientes

```
GET {{base_url}}/expedientes/buscar?termino=fraude
Authorization: Bearer {{token}}
```

### Dashboard de Reportes

```
GET {{base_url}}/reportes/dashboard
Authorization: Bearer {{token}}
```

## ⚙️ Configuración del Entorno

Si deseas cambiar el servidor, edita la variable `base_url`:

```
Desarrollo:  http://localhost:5001/api/v1
Producción:  https://api.dicri.gob.gt/api/v1
```

## 🐛 Solución de Problemas

### Error 401 Unauthorized
- ✅ Ejecutar el endpoint de Login primero
- ✅ Verificar que el token no haya expirado (válido 24h)
- ✅ Verificar que el entorno "DICRI - Desarrollo" esté seleccionado

### Error 403 Forbidden
- ✅ Verificar que tu rol tenga permisos para ese endpoint
- ✅ Los endpoints de Usuarios requieren rol Administrador
- ✅ Los reportes requieren rol Coordinador o Administrador

### Error 404 Not Found
- ✅ Verificar que el servidor esté corriendo en `http://localhost:5001`
- ✅ Verificar que la variable `base_url` esté configurada correctamente

### Token Expirado
- ✅ Ejecutar nuevamente el endpoint de Login
- ✅ El token JWT expira después de 24 horas

## 📝 Notas Importantes

1. **Orden de Ejecución**: Siempre ejecutar Login primero
2. **Tokens Automáticos**: El token se actualiza automáticamente al hacer login
3. **Variables Dinámicas**: Usa `{{$randomInt}}` para generar números únicos
4. **Tests Incluidos**: Todos los endpoints tienen tests de validación
5. **Workflow Completo**: Un expediente debe tener al menos 1 indicio antes de enviarse a revisión

## 🎓 Recursos Adicionales

- **Swagger UI**: http://localhost:5001/api-docs
- **Health Check**: http://localhost:5001/health
- **Documentación API**: Ver Swagger para detalles de cada endpoint

## 👥 Soporte

Para problemas o dudas sobre la API, contactar al equipo de desarrollo del DICRI.

---

**Versión**: 1.0.0  
**Última Actualización**: 23 de Noviembre de 2025  
**Total de Endpoints**: 30
