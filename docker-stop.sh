#!/bin/bash

# Script para detener servicios Docker - Sistema DICRI
# Autor: Proyecto DICRI
# Fecha: 2025-11-23

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  🛑 DICRI - Detener Servicios Docker"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Preguntar si desea eliminar volúmenes
read -p "¿Deseas eliminar también los volúmenes (datos de la BD)? (s/n): " -n 1 -r
echo
echo ""

if [[ $REPLY =~ ^[Ss]$ ]]; then
    print_warning "Deteniendo servicios y eliminando volúmenes..."
    docker-compose down -v
    print_success "Servicios detenidos y volúmenes eliminados"
else
    print_info "Deteniendo servicios (manteniendo volúmenes)..."
    docker-compose down
    print_success "Servicios detenidos (datos preservados)"
fi

# Verificar que no queden contenedores
RUNNING=$(docker ps -q --filter "name=dicri" | wc -l)
if [ "$RUNNING" -eq 0 ]; then
    print_success "Todos los contenedores DICRI están detenidos"
else
    print_warning "Aún hay $RUNNING contenedor(es) corriendo"
    docker ps --filter "name=dicri"
fi

echo ""
print_info "Para volver a iniciar los servicios ejecuta:"
echo "  ./docker-start.sh"
echo ""
