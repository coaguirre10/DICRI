#!/bin/bash

echo "🚀 Iniciando servidores DICRI..."

# Limpiar procesos previos
pkill -9 -f "node src/server.js" 2>/dev/null
pkill -9 -f "vite" 2>/dev/null
sleep 2

# Iniciar backend
echo "📦 Iniciando backend en puerto 5001..."
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend
node src/server.js &
BACKEND_PID=$!
echo "Backend PID: $BACKEND_PID"

# Esperar a que el backend inicie
sleep 3

# Verificar backend
if curl -s http://localhost:5001/health > /dev/null; then
    echo "✅ Backend funcionando correctamente"
else
    echo "❌ Error: Backend no responde"
    exit 1
fi

# Iniciar frontend
echo "🎨 Iniciando frontend en puerto 3000..."
cd /Users/caguirre/Desktop/Proyecto_DICRI/frontend
npm run dev &
FRONTEND_PID=$!
echo "Frontend PID: $FRONTEND_PID"

echo ""
echo "✨ Servidores iniciados:"
echo "   Backend:  http://localhost:5001"
echo "   Frontend: http://localhost:3000"
echo ""
echo "Para detener los servidores:"
echo "   kill $BACKEND_PID $FRONTEND_PID"
