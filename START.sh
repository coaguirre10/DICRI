#!/bin/bash
echo "Iniciando DICRI..."
pkill -9 -f "minimal-server\|vite" 2>/dev/null
sleep 1
cd /Users/caguirre/Desktop/Proyecto_DICRI/backend && nohup node minimal-server.cjs > /tmp/backend.log 2>&1 &
sleep 2
cd /Users/caguirre/Desktop/Proyecto_DICRI/frontend && nohup npm run dev > /tmp/frontend.log 2>&1 &
sleep 5
echo ""
echo "Backend: http://localhost:5001 ($(curl -s http://localhost:5001/health && echo OK || echo FAIL))"
echo "Frontend: $(lsof -ti:3001 >/dev/null && echo "http://localhost:3001" || echo "http://localhost:3000")"
echo ""
echo "Logs: tail -f /tmp/backend.log /tmp/frontend.log"
