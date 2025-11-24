#!/bin/bash

# Script de pruebas manuales con cURL
# DICRI API Testing

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║        DICRI API - PRUEBAS CON cURL                        ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""

# Color codes
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

BASE_URL="http://localhost:5001"

echo -e "${YELLOW}[TEST 1]${NC} Health Check"
echo "GET $BASE_URL/health"
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" $BASE_URL/health
echo ""
echo ""

echo -e "${YELLOW}[TEST 2]${NC} Login - Usuario Admin (Válido)"
echo "POST $BASE_URL/api/v1/auth/login"
echo '{"usuario":"admin","contrasena":"admin123"}'
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" -X POST $BASE_URL/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"usuario":"admin","contrasena":"admin123"}'
echo ""
echo ""

echo -e "${YELLOW}[TEST 3]${NC} Login - Usuario Investigador (Válido)"
echo "POST $BASE_URL/api/v1/auth/login"
echo '{"usuario":"investigador","contrasena":"inv123"}'
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" -X POST $BASE_URL/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"usuario":"investigador","contrasena":"inv123"}'
echo ""
echo ""

echo -e "${YELLOW}[TEST 4]${NC} Login - Credenciales Incorrectas (debe fallar)"
echo "POST $BASE_URL/api/v1/auth/login"
echo '{"usuario":"admin","contrasena":"wrongpassword"}'
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" -X POST $BASE_URL/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"usuario":"admin","contrasena":"wrongpassword"}'
echo ""
echo ""

echo -e "${YELLOW}[TEST 5]${NC} Login - Campos Faltantes (debe fallar)"
echo "POST $BASE_URL/api/v1/auth/login"
echo '{"usuario":"admin"}'
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" -X POST $BASE_URL/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"usuario":"admin"}'
echo ""
echo ""

echo -e "${YELLOW}[TEST 6]${NC} Listar Expedientes"
echo "GET $BASE_URL/api/v1/expedientes"
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" $BASE_URL/api/v1/expedientes
echo ""
echo ""

echo -e "${YELLOW}[TEST 7]${NC} Listar Indicios"
echo "GET $BASE_URL/api/v1/indicios"
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" $BASE_URL/api/v1/indicios
echo ""
echo ""

echo -e "${YELLOW}[TEST 8]${NC} Endpoint No Existente (debe retornar 404)"
echo "GET $BASE_URL/api/v1/noexiste"
echo "---"
curl -s -w "\nHTTP Status: %{http_code}\n" $BASE_URL/api/v1/noexiste
echo ""
echo ""

echo "╔════════════════════════════════════════════════════════════╗"
echo "║                    PRUEBAS COMPLETADAS                     ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
