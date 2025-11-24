# 🐳 Sistema DICRI - Configuración Docker

[![Docker](https://img.shields.io/badge/Docker-Ready-blue)](https://www.docker.com/)
[![Docker Compose](https://img.shields.io/badge/Docker%20Compose-3.8-blue)](https://docs.docker.com/compose/)

## 📦 Arquitectura de Contenedores

```
┌─────────────────────────────────────────────────────────┐
│                    Docker Network                        │
│                   (dicri-network)                        │
│                                                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐ │
│  │   Frontend   │  │   Backend    │  │  SQL Server  │ │
│  │              │  │              │  │              │ │
│  │  React+Vite  │  │  Node+Express│  │   MSSQL      │ │
│  │    Nginx     │  │              │  │   2022       │ │
│  │              │  │              │  │              │ │
│  │  Port: 3000  │  │  Port: 5001  │  │  Port: 1433  │ │
│  └──────────────┘  └──────────────┘  └──────────────┘ │
│         │                 │                  │          │
│         └────────┬────────┴────────┬─────────┘         │
│                  │                 │                    │
│           ┌──────▼────────┐ ┌─────▼──────┐            │
│           │   Volúmenes    │ │   Logs     │            │
│           │  Persistentes  │ │  & Uploads │            │
│           └────────────────┘ └────────────┘            │
└─────────────────────────────────────────────────────────┘
```

## 🚀 Inicio Rápido

### Opción 1: Script Automático (Recomendado)

```bash
./docker-start.sh
```

### Opción 2: Make

```bash
make install
```

### Opción 3: Docker Compose Manual

```bash
# Copiar variables de entorno
cp .env.docker .env

# Iniciar servicios
docker-compose up -d --build

# Ver logs
docker-compose logs -f
```

## 📋 Comandos Disponibles

### Con Make (Recomendado)

```bash
make help              # Ver todos los comandos
make install           # Instalación inicial completa
make up                # Iniciar servicios
make down              # Detener servicios
make logs              # Ver logs
make restart           # Reiniciar servicios
make clean             # Limpiar todo
make dev               # Modo desarrollo
make db-backup         # Backup de BD
```

### Con Docker Compose

```bash
docker-compose up -d              # Iniciar
docker-compose down               # Detener
docker-compose logs -f            # Logs
docker-compose ps                 # Estado
docker-compose restart backend    # Reiniciar servicio
```

### Con Scripts Bash

```bash
./docker-start.sh      # Iniciar con verificaciones
./docker-stop.sh       # Detener servicios
```

## 🔧 Configuración

### Archivos de Configuración

- **docker-compose.yml** - Producción
- **docker-compose.dev.yml** - Desarrollo
- **.env.docker** - Template de variables
- **.env** - Variables locales (crear desde .env.docker)

### Variables de Entorno Principales

```env
# Base de Datos
DB_PASSWORD=Cris1090
DB_DATABASE=DICRI_DB

# JWT
JWT_SECRET=tu-secret-key-super-seguro

# Puertos
BACKEND_PORT=5001
FRONTEND_PORT=3000
DB_PORT=1433
```

## 📊 Servicios

### Frontend
- **Imagen:** Node 18 Alpine + Nginx
- **Puerto:** 3000
- **Tecnologías:** React 18, Vite, Nginx
- **Build:** Multi-stage (optimizado)

### Backend
- **Imagen:** Node 18 Alpine
- **Puerto:** 5001
- **Tecnologías:** Node.js, Express, JWT
- **Base de datos:** SQL Server via mssql

### SQL Server
- **Imagen:** mcr.microsoft.com/mssql/server:2022-latest
- **Puerto:** 1433
- **Usuario:** sa
- **Password:** Cris1090 (configurable)

## 🔒 Seguridad

### Checklist de Producción

- [ ] Cambiar `DB_PASSWORD` a valor seguro
- [ ] Cambiar `JWT_SECRET` a valor único
- [ ] Configurar CORS para dominio específico
- [ ] Habilitar SSL/TLS
- [ ] Configurar firewall
- [ ] Usar Docker secrets para credenciales
- [ ] Implementar rate limiting
- [ ] Configurar logs centralizados

### Ejemplo de Producción Segura

```yaml
# docker-compose.prod.yml
services:
  backend:
    secrets:
      - db_password
      - jwt_secret
    environment:
      - DB_PASSWORD_FILE=/run/secrets/db_password
      - JWT_SECRET_FILE=/run/secrets/jwt_secret

secrets:
  db_password:
    file: ./secrets/db_password.txt
  jwt_secret:
    file: ./secrets/jwt_secret.txt
```

## 📈 Monitoreo

### Health Checks Configurados

Todos los servicios tienen health checks automáticos:

- **Backend:** GET /health cada 30s
- **Frontend:** HTTP check puerto 80 cada 30s
- **SQL Server:** sqlcmd query cada 30s

### Ver Estado

```bash
# Con make
make health
make stats

# Con docker
docker ps --format "table {{.Names}}\t{{.Status}}"
docker stats --no-stream
```

## 🗄️ Base de Datos

### Backup

```bash
# Con make
make db-backup

# Manual
docker exec dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090 \
  -Q "BACKUP DATABASE DICRI_DB TO DISK='/var/opt/mssql/backup/DICRI_DB.bak'"
```

### Restaurar

```bash
docker exec dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090 \
  -Q "RESTORE DATABASE DICRI_DB FROM DISK='/var/opt/mssql/backup/DICRI_DB.bak'"
```

### Conectar

```bash
# Con make
make db-shell

# Manual
docker exec -it dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
  -S localhost -U sa -P Cris1090
```

## 🐛 Troubleshooting

### Problema: Puerto en uso

```bash
# Verificar qué usa el puerto
lsof -i :5001

# Cambiar puerto en .env
BACKEND_PORT=5002
```

### Problema: SQL Server no inicia

```bash
# Ver logs
docker-compose logs sqlserver

# Verificar recursos (necesita 2GB RAM)
docker stats

# Limpiar y reiniciar
docker-compose down -v
docker-compose up -d sqlserver
```

### Problema: Build falla

```bash
# Limpiar cache
docker-compose build --no-cache

# Limpiar sistema
docker system prune -a
```

## 🔄 Modo Desarrollo

Para desarrollo con hot-reload:

```bash
# Iniciar en modo desarrollo
make dev

# O manualmente
docker-compose -f docker-compose.dev.yml up
```

**Características del modo desarrollo:**
- Hot reload en backend (nodemon)
- Hot reload en frontend (Vite HMR)
- Volúmenes montados para cambios en tiempo real
- Puerto de debug: 9229 (backend)

## 📝 Estructura de Archivos Docker

```
Proyecto_DICRI/
├── docker-compose.yml           # Producción
├── docker-compose.dev.yml       # Desarrollo
├── .env.docker                  # Template
├── .env                         # Local (gitignored)
├── Makefile                     # Comandos simplificados
├── docker-start.sh              # Script de inicio
├── docker-stop.sh               # Script de parada
├── DOCKER_DEPLOY.md            # Documentación completa
│
├── backend/
│   ├── Dockerfile              # Producción
│   ├── Dockerfile.dev          # Desarrollo
│   ├── .dockerignore
│   ├── uploads/                # Volumen persistente
│   └── logs/                   # Volumen persistente
│
├── frontend/
│   ├── Dockerfile              # Producción
│   ├── Dockerfile.dev          # Desarrollo
│   ├── .dockerignore
│   └── nginx.conf              # Configuración Nginx
│
└── database/
    └── backup/                 # Backups de BD
```

## 🌐 Despliegue en Producción

### Docker Swarm

```bash
docker swarm init
docker stack deploy -c docker-compose.yml dicri
```

### Kubernetes

```bash
kompose convert -f docker-compose.yml
kubectl apply -f .
```

### Cloud Providers

- **AWS:** ECS/Fargate
- **Azure:** Container Instances
- **Google Cloud:** Cloud Run
- **DigitalOcean:** App Platform

## 📚 Recursos

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose](https://docs.docker.com/compose/)
- [SQL Server on Docker](https://hub.docker.com/_/microsoft-mssql-server)
- [DOCKER_DEPLOY.md](./DOCKER_DEPLOY.md) - Documentación completa

## 🆘 Soporte

Para más información ver:
- `make help` - Lista de comandos
- `./DOCKER_DEPLOY.md` - Guía completa
- `docker-compose logs` - Logs del sistema
