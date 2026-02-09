#!/bin/bash
# VPS Deployment Helper Script
# Usage: ./deploy.sh <app-directory> [build|restart|update]

set -e

VPS_HOST="root@31.97.125.28"
APP_DIR="$1"
ACTION="${2:-deploy}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

if [ -z "$APP_DIR" ]; then
    echo -e "${RED}Error: App directory is required${NC}"
    echo "Usage: $0 <app-directory> [deploy|build|restart|update]"
    exit 1
fi

echo -e "${GREEN}=== VPS Deployment Tool ===${NC}"
echo "App Directory: $APP_DIR"
echo "Action: $ACTION"
echo ""

case "$ACTION" in
    deploy)
        echo -e "${YELLOW}Deploying application...${NC}"
        # Upload files to VPS
        echo "Uploading files..."
        scp -r "$APP_DIR" "$VPS_HOST:/root/"
        
        # Deploy on VPS
        APP_NAME=$(basename "$APP_DIR")
        ssh "$VPS_HOST" "cd /root/$APP_NAME && docker compose up -d"
        
        echo -e "${GREEN}Deployment complete!${NC}"
        echo "Checking status..."
        ssh "$VPS_HOST" "cd /root/$APP_NAME && docker compose ps"
        ;;
        
    build)
        echo -e "${YELLOW}Rebuilding application...${NC}"
        APP_NAME=$(basename "$APP_DIR")
        ssh "$VPS_HOST" "cd /root/$APP_NAME && docker compose down && docker compose build --no-cache && docker compose up -d"
        echo -e "${GREEN}Rebuild complete!${NC}"
        ;;
        
    restart)
        echo -e "${YELLOW}Restarting application...${NC}"
        APP_NAME=$(basename "$APP_DIR")
        ssh "$VPS_HOST" "cd /root/$APP_NAME && docker compose down && docker compose up -d"
        echo -e "${GREEN}Restart complete!${NC}"
        ;;
        
    update)
        echo -e "${YELLOW}Updating application...${NC}"
        APP_NAME=$(basename "$APP_DIR")
        
        # Upload new files
        echo "Uploading updated files..."
        scp -r "$APP_DIR"/* "$VPS_HOST:/root/$APP_NAME/"
        
        # Rebuild and restart
        ssh "$VPS_HOST" "cd /root/$APP_NAME && docker compose up -d --force-recreate --build"
        
        echo -e "${GREEN}Update complete!${NC}"
        ;;
        
    logs)
        echo -e "${YELLOW}Fetching logs...${NC}"
        APP_NAME=$(basename "$APP_DIR")
        ssh "$VPS_HOST" "cd /root/$APP_NAME && docker compose logs --tail 50"
        ;;
        
    *)
        echo -e "${RED}Unknown action: $ACTION${NC}"
        echo "Valid actions: deploy, build, restart, update, logs"
        exit 1
        ;;
esac
