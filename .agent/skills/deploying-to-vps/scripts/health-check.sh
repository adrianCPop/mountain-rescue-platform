#!/bin/bash
# Health Check Script for VPS Applications
# Checks the health of all deployed applications

VPS_HOST="root@31.97.125.28"

echo "=== VPS Health Check ==="
echo ""

# Run health check on VPS
ssh "$VPS_HOST" 'bash -s' << 'ENDSSH'
echo "=== Container Status ==="
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "=== Application Health Checks ==="

# n8n
echo -n "n8n: "
curl -s -o /dev/null -w "%{http_code}" http://localhost:5678 || echo "N/A"

# Portfolio Frontend
echo -n "Portfolio Frontend: "
curl -s -o /dev/null -w "%{http_code}" http://localhost:3000

# Portfolio Backend
echo -n "Portfolio Backend: "
curl -s -o /dev/null -w "%{http_code}" http://localhost:8002/health

# Validator API
echo -n "Validator API: "
curl -s -o /dev/null -w "%{http_code}" http://localhost:5000/ 2>&1 || echo "N/A"

# Peppol Validator
echo -n "Peppol Validator: "
curl -s -o /dev/null -w "%{http_code}" http://localhost:8081/ 2>&1 || echo "N/A"

echo ""
echo "=== Disk Usage ==="
df -h | grep -E "Filesystem|/dev/sda"

echo ""
echo "=== Docker Disk Usage ==="
docker system df
ENDSSH

echo ""
echo "=== Health Check Complete ==="
