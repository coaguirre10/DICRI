# 🐳 Despliegue con Docker - Sistema DICRI

## 📋 Requisitos Previos

- Docker Engine 20.10 o superior
- Docker Compose 2.0 o superior
- 4GB de RAM disponible (mínimo)
- 10GB de espacio en disco

## 🚀 Inicio Rápido

### 1. Clonar/Preparar el Proyecto

```bash
cd /Users/caguirre/Desktop/Proyecto_DICRI
```

### 2. Configurar Variables de Entorno

```bash
# Copiar archivo de ejemplo
cp .env.docker .env

# Editar valores (opcional)
nano .env
```

### 3. Construir y Levantar Contenedores

```bash
# Construir imágenes y levantar servicios
docker-compose up -d --build

# Ver logs en tiempo real
docker-compose logs -f

# Ver logs de un servicio específico
docker-compose logs -f backend
docker-compose logs -f frontend
docker-compose logs -f sqlserver
```

### 4. Verificar Estado de los Servicios

```bash
# Ver estado de contenedores
docker-compose ps

# Verificar health checks
docker ps --format "table {{.Names}}\t{{.Status}}"
```

### 5. Acceder a la Aplicación

- **Frontend:** http://localhost:3000
- **Backend API:** http://localhost:5001
- **Health Check:** http://localhost:5001/health
- **SQL Server:** localhost:1433

## 📦 Servicios Incluidos

### 🗄️ SQL Server
- **Imagen:** mcr.microsoft.com/mssql/server:2022-latest
- **Puerto:** 1433
- **Usuario:** sa
- **Password:** Cris1090 (configurable en .env)
- **Base de datos:** DICRI_DB

### 🔧 Backend API
- **Tecnología:** Node.js 18 + Express
- **Puerto:** 5001
- **Endpoints:** /api/v1/*
- **Autenticación:** JWT

### 🎨 Frontend
- **Tecnología:** React 18 + Vite + Nginx
- **Puerto:** 3000
- **Servidor:** Nginx Alpine

## 🔨 Comandos Útiles

### Gestión de Contenedores

```bash
# Detener todos los servicios
docker-compose down

# Detener y eliminar volúmenes
docker-compose down -v

# Reiniciar un servicio específico
docker-compose restart backend
docker-compose restart frontend
docker-compose restart sqlserver

# Reconstruir un servicio
docker-compose up -d --build backend
```

### Logs y Debugging

```bash
# Ver últimas 100 líneas de logs
docker-compose logs --tail=100

# Seguir logs en tiempo real
docker-compose logs -f

# Logs de un servicio específico
docker-compose logs -f backend

# Acceder al contenedor
docker exec -it dicri-backend sh
docker exec -it dicri-frontend sh
docker exec -it dicri-sqlserver bash
```

### Base de Datos

```bash
# Conectar a SQL Server
docker exec -it dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090

# Backup de la base de datos
docker exec dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090 \
  -Q "BACKUP DATABASE DICRI_DB TO DISK='/var/opt/mssql/backup/DICRI_DB.bak'"

# Copiar backup al host
docker cp dicri-sqlserver:/var/opt/mssql/backup/DICRI_DB.bak ./backup/
```

### Mantenimiento

```bash
# Ver uso de recursos
docker stats

# Limpiar imágenes no utilizadas
docker image prune -a

# Limpiar volúmenes no utilizados
docker volume prune

# Ver espacio utilizado
docker system df
```

## 🔧 Configuración Avanzada

### Variables de Entorno (.env)

```env
# Base de Datos
DB_PASSWORD=TuPasswordSeguro123
DB_DATABASE=DICRI_DB

# JWT
JWT_SECRET=tu-secreto-jwt-super-seguro-cambiar-en-produccion

# Puertos (si hay conflictos)
BACKEND_PORT=5001
FRONTEND_PORT=3000
DB_PORT=1433
```

### Volúmenes Persistentes

Los datos se guardan en volúmenes Docker:

- **sqlserver-data:** Base de datos SQL Server
- **backend/uploads:** Archivos subidos
- **backend/logs:** Logs del backend

```bash
# Ver volúmenes
docker volume ls

# Inspeccionar volumen
docker volume inspect dicri-sqlserver-data

# Hacer backup de volumen
docker run --rm \
  -v dicri-sqlserver-data:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/sqlserver-backup.tar.gz /data
```

## 🔒 Seguridad en Producción

### Checklist de Seguridad

- [ ] Cambiar contraseña de SA de SQL Server
- [ ] Cambiar JWT_SECRET a un valor único y seguro
- [ ] Configurar CORS solo para dominios permitidos
- [ ] Habilitar SSL/TLS en Nginx
- [ ] Configurar firewall en puertos expuestos
- [ ] Usar secretos de Docker para credenciales
- [ ] Implementar rate limiting
- [ ] Configurar logs centralizados

### Ejemplo con Docker Secrets

```yaml
# docker-compose.prod.yml
services:
  backend:
    secrets:
      - db_password
      - jwt_secret

secrets:
  db_password:
    file: ./secrets/db_password.txt
  jwt_secret:
    file: ./secrets/jwt_secret.txt
```

## 🌐 Despliegue en Producción

### Usando Docker Swarm

```bash
# Inicializar swarm
docker swarm init

# Desplegar stack
docker stack deploy -c docker-compose.yml dicri

# Ver servicios
docker service ls

# Escalar servicio
docker service scale dicri_backend=3
```

### Usando Kubernetes

```bash
# Convertir docker-compose a kubernetes
kompose convert -f docker-compose.yml

# Aplicar configuración
kubectl apply -f .
```

## 📊 Monitoreo

### Health Checks Configurados

Todos los servicios tienen health checks:

- **Backend:** GET /health cada 30s
- **Frontend:** HTTP check en puerto 80 cada 30s
- **SQL Server:** sqlcmd query cada 30s

### Ver Estado de Health Checks

```bash
docker inspect dicri-backend | grep -A 10 "Health"
docker inspect dicri-frontend | grep -A 10 "Health"
docker inspect dicri-sqlserver | grep -A 10 "Health"
```

## 🐛 Troubleshooting

### Problema: Contenedor de SQL Server no inicia

```bash
# Verificar logs
docker-compose logs sqlserver

# Verificar recursos
docker stats dicri-sqlserver

# Eliminar volumen y reiniciar
docker-compose down -v
docker-compose up -d sqlserver
```

### Problema: Backend no puede conectar a SQL Server

```bash
# Verificar que SQL Server esté healthy
docker-compose ps

# Probar conexión desde backend
docker exec -it dicri-backend ping sqlserver

# Verificar variables de entorno
docker exec dicri-backend env | grep DB_
```

### Problema: Frontend muestra error 502

```bash
# Verificar que backend esté corriendo
curl http://localhost:5001/health

# Ver logs de nginx
docker-compose logs frontend

# Reconstruir frontend
docker-compose up -d --build frontend
```

### Problema: Puertos en uso

```bash
# Verificar qué proceso usa el puerto
lsof -i :5001
lsof -i :3000
lsof -i :1433

# Cambiar puertos en .env
BACKEND_PORT=5002
FRONTEND_PORT=3001
DB_PORT=1434

# Reiniciar con nuevos puertos
docker-compose down
docker-compose up -d
```

## 📈 Optimización

### Build Cache

```bash
# Build sin cache
docker-compose build --no-cache

# Build con cache paralelo
COMPOSE_DOCKER_CLI_BUILD=1 DOCKER_BUILDKIT=1 docker-compose build
```

### Multi-stage Build

Los Dockerfiles ya usan multi-stage builds para optimizar tamaño:

- **Backend:** 
  - Etapa builder: Instala dependencias
  - Etapa production: Solo runtime + código
  
- **Frontend:**
  - Etapa builder: Build de Vite
  - Etapa production: Nginx + archivos estáticos

## 📝 Notas Adicionales

### Tiempo de Inicio

- SQL Server: ~60 segundos
- Backend: ~20 segundos (después de SQL Server)
- Frontend: ~10 segundos

### Puertos Expuestos

| Servicio | Puerto Host | Puerto Container | Protocolo |
|----------|-------------|------------------|-----------|
| Frontend | 3000 | 80 | HTTP |
| Backend | 5001 | 5001 | HTTP |
| SQL Server | 1433 | 1433 | TCP |

### Recursos Recomendados

| Servicio | CPU | RAM | Disco |
|----------|-----|-----|-------|
| SQL Server | 1 core | 2GB | 5GB |
| Backend | 0.5 core | 512MB | 1GB |
| Frontend | 0.25 core | 256MB | 100MB |

## 🆘 Soporte

Para más información:
- Documentación Docker: https://docs.docker.com
- Docker Compose: https://docs.docker.com/compose
- SQL Server en Docker: https://hub.docker.com/_/microsoft-mssql-server
