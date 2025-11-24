# Makefile para Sistema DICRI con Docker
# Simplifica comandos de Docker Compose

.PHONY: help build up down restart logs ps clean dev prod test backup restore

# Variables
COMPOSE_FILE = docker-compose.yml
COMPOSE_DEV = docker-compose.dev.yml
PROJECT_NAME = dicri

# Colores
BLUE = \033[0;34m
GREEN = \033[0;32m
YELLOW = \033[1;33m
NC = \033[0m

help: ## Mostrar esta ayuda
	@echo ""
	@echo "$(BLUE)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)  Sistema DICRI - Comandos Docker$(NC)"
	@echo "$(BLUE)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}'
	@echo ""

# Comandos de Producción
build: ## Construir imágenes de producción
	@echo "$(BLUE)Construyendo imágenes de producción...$(NC)"
	docker-compose -f $(COMPOSE_FILE) build

up: ## Iniciar servicios en producción
	@echo "$(BLUE)Iniciando servicios de producción...$(NC)"
	docker-compose -f $(COMPOSE_FILE) up -d
	@echo "$(GREEN)✅ Servicios iniciados$(NC)"
	@echo ""
	@echo "Frontend:     http://localhost:3000"
	@echo "Backend API:  http://localhost:5001"
	@echo "SQL Server:   localhost:1433"

down: ## Detener servicios
	@echo "$(BLUE)Deteniendo servicios...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down

restart: ## Reiniciar servicios
	@echo "$(BLUE)Reiniciando servicios...$(NC)"
	docker-compose -f $(COMPOSE_FILE) restart

logs: ## Ver logs de todos los servicios
	docker-compose -f $(COMPOSE_FILE) logs -f

logs-backend: ## Ver logs del backend
	docker-compose -f $(COMPOSE_FILE) logs -f backend

logs-frontend: ## Ver logs del frontend
	docker-compose -f $(COMPOSE_FILE) logs -f frontend

logs-db: ## Ver logs de SQL Server
	docker-compose -f $(COMPOSE_FILE) logs -f sqlserver

ps: ## Ver estado de contenedores
	docker-compose -f $(COMPOSE_FILE) ps

# Comandos de Desarrollo
dev-build: ## Construir imágenes de desarrollo
	@echo "$(BLUE)Construyendo imágenes de desarrollo...$(NC)"
	docker-compose -f $(COMPOSE_DEV) build

dev-up: ## Iniciar servicios en modo desarrollo
	@echo "$(BLUE)Iniciando servicios de desarrollo...$(NC)"
	docker-compose -f $(COMPOSE_DEV) up -d
	@echo "$(GREEN)✅ Servicios de desarrollo iniciados$(NC)"

dev-down: ## Detener servicios de desarrollo
	docker-compose -f $(COMPOSE_DEV) down

dev-logs: ## Ver logs en desarrollo
	docker-compose -f $(COMPOSE_DEV) logs -f

dev: dev-build dev-up dev-logs ## Build, up y logs de desarrollo

# Comandos de Limpieza
clean: ## Limpiar contenedores, volúmenes e imágenes
	@echo "$(YELLOW)⚠️  Limpiando todo...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down -v
	docker-compose -f $(COMPOSE_DEV) down -v
	docker system prune -f

clean-volumes: ## Eliminar solo volúmenes
	@echo "$(YELLOW)⚠️  Eliminando volúmenes...$(NC)"
	docker-compose -f $(COMPOSE_FILE) down -v

reset: clean build up ## Limpiar y reconstruir todo

# Comandos de Base de Datos
db-backup: ## Crear backup de la base de datos
	@echo "$(BLUE)Creando backup...$(NC)"
	mkdir -p database/backup
	docker exec dicri-sqlserver /opt/mssql-tools/bin/sqlcmd \
		-S localhost -U sa -P Cris1090 \
		-Q "BACKUP DATABASE DICRI_DB TO DISK='/var/opt/mssql/backup/DICRI_DB_$$(date +%Y%m%d_%H%M%S).bak'"
	docker cp dicri-sqlserver:/var/opt/mssql/backup/. ./database/backup/
	@echo "$(GREEN)✅ Backup creado en database/backup/$(NC)"

db-restore: ## Restaurar backup de base de datos
	@echo "$(YELLOW)Restaurar backup (implementar manualmente)$(NC)"

db-shell: ## Conectar a SQL Server shell
	docker exec -it dicri-sqlserver /opt/mssql-tools/bin/sqlcmd -S localhost -U sa -P Cris1090

# Comandos de Shell
shell-backend: ## Acceder al shell del backend
	docker exec -it dicri-backend sh

shell-frontend: ## Acceder al shell del frontend
	docker exec -it dicri-frontend sh

shell-db: ## Acceder al shell de SQL Server
	docker exec -it dicri-sqlserver bash

# Comandos de Monitoreo
health: ## Verificar health checks
	@echo "$(BLUE)Verificando health checks...$(NC)"
	@docker ps --format "table {{.Names}}\t{{.Status}}" | grep dicri

stats: ## Ver estadísticas de recursos
	docker stats --no-stream dicri-backend dicri-frontend dicri-sqlserver

# Producción
prod: build up ## Alias para build + up en producción

# Instalación inicial
install: ## Instalación inicial completa
	@echo "$(BLUE)Instalación inicial...$(NC)"
	@if [ ! -f .env ]; then cp .env.docker .env; echo "$(GREEN)✅ .env creado$(NC)"; fi
	@mkdir -p backend/uploads backend/logs database/backup
	@echo "$(GREEN)✅ Directorios creados$(NC)"
	@$(MAKE) build
	@$(MAKE) up
	@echo ""
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo "$(GREEN)  ✨ Instalación completada$(NC)"
	@echo "$(GREEN)━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━$(NC)"
	@echo ""

# Default
.DEFAULT_GOAL := help
