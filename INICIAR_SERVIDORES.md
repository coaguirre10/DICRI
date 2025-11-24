# Instrucciones para Iniciar los Servidores

## IMPORTANTE: Necesitas 2 terminales separadas

### Terminal 1 - Backend (Puerto 5001)

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
node src/server.js
```

Deberías ver:
```
DICRI - API de Gestión de Evidencias
Servidor corriendo en: http://localhost:5001
✅ Conexión a SQL Server establecida correctamente
```

**NO CIERRES ESTA TERMINAL** - Déjala corriendo

---

### Terminal 2 - Frontend (Puerto 3000)

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/frontend
npm run dev
```

Deberías ver:
```
VITE v5.4.21  ready in XXX ms

  ➜  Local:   http://localhost:3000/
  ➜  press h + enter to show help
```

**NO CIERRES ESTA TERMINAL** - Déjala corriendo

---

## Probar la Aplicación

1. Abre tu navegador en: **http://localhost:3000**

2. Deberías ver la pantalla de login

3. Usa estas credenciales:
   - **Administrador**: usuario: `admin` / contraseña: `admin123`
   - **Coordinador**: usuario: `jperez` / contraseña: `coord123`
   - **Técnico**: usuario: `mlopez` / contraseña: `tecnico123`

---

## Verificar que todo funciona

En una **tercera terminal** (opcional):

```bash
# Verificar que el backend responde
curl http://localhost:5001/health

# Verificar que el frontend está sirviendo
curl -I http://localhost:3000

# Ver qué está escuchando en los puertos
lsof -i :5001
lsof -i :3000
```

---

## Si algo falla

### Backend no inicia:
```bash
# Verificar que SQL Server está corriendo
# Verificar que las credenciales en backend/.env son correctas:
# DB_PASSWORD=Cris1090
```

### Frontend no inicia:
```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI/frontend
rm -rf node_modules/.vite
npm run dev
```

### Puerto ocupado:
```bash
# Para el puerto 5001
lsof -i :5001 | grep LISTEN | awk '{print $2}' | xargs kill

# Para el puerto 3000  
lsof -i :3000 | grep LISTEN | awk '{print $2}' | xargs kill
```
