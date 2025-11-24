#!/bin/bash

# Script de inicio rápido para Docker - Sistema DICRI
# Autor: Proyecto DICRI
# Fecha: 2025-11-23

set -e

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Función para imprimir con color
print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Banner
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  🐳 DICRI - Despliegue con Docker"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Verificar requisitos
print_info "Verificando requisitos..."

if ! command -v docker &> /dev/null; then
    print_error "Docker no está instalado"
    exit 1
fi
print_success "Docker instalado: $(docker --version)"

if ! command -v docker-compose &> /dev/null; then
    print_error "Docker Compose no está instalado"
    exit 1
fi
print_success "Docker Compose instalado: $(docker-compose --version)"

# Verificar que Docker está corriendo
if ! docker info &> /dev/null; then
    print_error "Docker no está corriendo. Inicia Docker Desktop."
    exit 1
fi
print_success "Docker está corriendo"

# Crear archivo .env si no existe
if [ ! -f .env ]; then
    print_warning "Archivo .env no encontrado"
    print_info "Creando .env desde .env.docker..."
    cp .env.docker .env
    print_success "Archivo .env creado"
else
    print_success "Archivo .env encontrado"
fi

# Crear directorios necesarios
print_info "Creando directorios necesarios..."
mkdir -p backend/uploads
mkdir -p backend/logs
mkdir -p database/backup
print_success "Directorios creados"

# Detener contenedores previos
print_info "Deteniendo contenedores previos (si existen)..."
docker-compose down 2>/dev/null || true

# Limpiar contenedores huérfanos
print_info "Limpiando contenedores huérfanos..."
docker-compose down --remove-orphans 2>/dev/null || true

# Construir imágenes
print_info "Construyendo imágenes Docker..."
echo ""
docker-compose build --no-cache

# Iniciar servicios
print_info "Iniciando servicios..."
echo ""
docker-compose up -d

# Esperar a que los servicios estén listos
print_info "Esperando a que los servicios estén listos..."
echo ""

# Función para esperar un servicio
wait_for_service() {
    local service=$1
    local max_attempts=30
    local attempt=1
    
    while [ $attempt -le $max_attempts ]; do
        if docker-compose ps | grep $service | grep -q "healthy\|Up"; then
            print_success "$service está listo"
            return 0
        fi
        echo -n "."
        sleep 2
        attempt=$((attempt + 1))
    done
    
    print_error "$service no está disponible después de $max_attempts intentos"
    return 1
}

# Esperar SQL Server (más tiempo porque tarda en iniciar)
print_info "Esperando SQL Server (puede tardar 60-90 segundos)..."
sleep 10
wait_for_service "sqlserver"

# Esperar Backend
print_info "Esperando Backend API..."
sleep 5
wait_for_service "backend"

# Esperar Frontend
print_info "Esperando Frontend..."
sleep 3
wait_for_service "frontend"

# Verificar health checks
echo ""
print_info "Verificando health checks..."
sleep 5

# Health check del backend
if curl -s http://localhost:5001/health > /dev/null 2>&1; then
    HEALTH_STATUS=$(curl -s http://localhost:5001/health | grep -o '"status":"[^"]*' | cut -d'"' -f4)
    if [ "$HEALTH_STATUS" = "healthy" ]; then
        print_success "Backend API: http://localhost:5001 - Estado: $HEALTH_STATUS"
    else
        print_warning "Backend API responde pero estado: $HEALTH_STATUS"
    fi
else
    print_warning "Backend API no responde aún en http://localhost:5001"
fi

# Health check del frontend
if curl -s http://localhost:3000 > /dev/null 2>&1; then
    print_success "Frontend: http://localhost:3000 - Disponible"
else
    print_warning "Frontend no responde aún en http://localhost:3000"
fi

# Mostrar estado de contenedores
echo ""
print_info "Estado de contenedores:"
echo ""
docker-compose ps

# Mostrar información final
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✨ Despliegue Completado"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
print_success "Servicios disponibles:"
echo ""
echo "  🎨 Frontend:     http://localhost:3000"
echo "  🔧 Backend API:  http://localhost:5001"
echo "  📊 Health Check: http://localhost:5001/health"
echo "  🗄️  SQL Server:   localhost:1433"
echo ""
print_info "Credenciales por defecto:"
echo ""
echo "  Usuario: admin"
echo "  Contraseña: admin123"
echo ""
print_info "Comandos útiles:"
echo ""
echo "  Ver logs:          docker-compose logs -f"
echo "  Detener:           docker-compose down"
echo "  Reiniciar:         docker-compose restart"
echo "  Estado:            docker-compose ps"
echo ""
print_warning "Nota: Si algún servicio no está disponible, espera unos segundos más"
print_warning "      SQL Server puede tardar hasta 90 segundos en estar completamente listo"
echo ""

# Preguntar si desea ver logs
read -p "¿Deseas ver los logs en tiempo real? (s/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Ss]$ ]]; then
    print_info "Mostrando logs... (Ctrl+C para salir)"
    echo ""
    docker-compose logs -f
fi
