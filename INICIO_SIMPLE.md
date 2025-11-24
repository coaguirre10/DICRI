# 🚀 DICRI - Instrucciones de Inicio

## ✅ Frontend Recreado Desde Cero

El frontend ha sido eliminado y recreado completamente con:
- ✅ React 18.2.0
- ✅ Vite 5.4.21
- ✅ React Router 6.20.0
- ✅ Axios 1.6.2
- ✅ Login simple y funcional (sin dependencias complejas)

---

## 📋 Pasos para Iniciar

### 1️⃣ Terminal 1 - Backend

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
node src/server.js
```

**Debes ver:**
```
DICRI - API de Gestión de Evidencias
Servidor corriendo en: http://localhost:5001
✅ Conexión a SQL Server establecida correctamente
```

⚠️ **NO CIERRES ESTA TERMINAL**

---

### 2️⃣ Terminal 2 - Frontend (NUEVA)

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/frontend
npm run dev
```

**Debes ver:**
```
VITE v5.4.21  ready in XXX ms

  ➜  Local:   http://localhost:3000/
  ➜  Network: use --host to expose
```

⚠️ **NO CIERRES ESTA TERMINAL**

---

### 3️⃣ Abrir Navegador

Abre: **http://localhost:3000**

Deberías ver una pantalla de login azul con:
- Campo Usuario
- Campo Contraseña
- Botón "Iniciar Sesión"
- Información de usuarios de prueba

---

## 🔑 Credenciales de Prueba

- **Administrador**: `admin` / `admin123`
- **Coordinador**: `jperez` / `coord123`
- **Técnico**: `mlopez` / `tecnico123`

---

## 🔍 Verificar que Todo Funciona

En una tercera terminal (opcional):

```bash
# Verificar backend
curl http://localhost:5001/health

# Verificar frontend
curl -I http://localhost:3000

# Ver puertos
lsof -i :5001
lsof -i :3000
```

---

## ❌ Si algo falla

### Backend no inicia:
```bash
# Verificar que SQL Server está corriendo
# Verificar credenciales en backend/.env: DB_PASSWORD=Cris1090
```

### Frontend no inicia:
```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/frontend
rm -rf node_modules/.vite
npm run dev
```

### Puerto ocupado:
```bash
# Backend (puerto 5001)
lsof -i :5001 | grep LISTEN | awk '{print $2}' | xargs kill -9

# Frontend (puerto 3000)
lsof -i :3000 | grep LISTEN | awk '{print $2}' | xargs kill -9
```

---

## 🎯 Qué Esperar

1. **Login aparece**: Pantalla azul con formulario ✅
2. **Ingresar credenciales**: admin / admin123
3. **Click "Iniciar Sesión"**
4. **Alert con token**: Verás un popup con parte del token
5. **Console log**: Abre DevTools (F12) para ver respuesta completa

El login guardará el token en localStorage para futuras peticiones.

---

## 📁 Estructura del Nuevo Frontend

```
frontend/
├── index.html          # Punto de entrada
├── package.json        # Dependencias
├── vite.config.js      # Configuración Vite
└── src/
    ├── main.jsx        # Inicialización React
    ├── App.jsx         # Router principal
    └── pages/
        └── Login.jsx   # Página de login (inline styles)
```

**Sin complejidad innecesaria - Solo lo esencial.**
