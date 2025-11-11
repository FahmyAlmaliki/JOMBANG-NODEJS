#!/bin/bash

# Weather Monitoring Dashboard - Deployment Script for Proxmox/Linux
echo "========================================="
echo "  Deploying Weather Monitoring Dashboard"
echo "========================================="
echo ""

# Variables - EDIT THESE!
WEB_ROOT="/var/www/html/weather-dashboard"
BACKUP_DIR="/var/backups/weather-dashboard"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}[ERROR] Please run as root (use sudo)${NC}"
    exit 1
fi

# Install dependencies if needed
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}[INFO] Installing dependencies...${NC}"
    npm install
    echo ""
fi

# Build
echo -e "${YELLOW}[INFO] Building for production...${NC}"
npm run build

if [ $? -ne 0 ]; then
    echo -e "${RED}[ERROR] Build failed!${NC}"
    exit 1
fi

# Create backup of existing deployment
if [ -d "$WEB_ROOT" ]; then
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    echo -e "${YELLOW}[INFO] Backing up existing deployment...${NC}"
    mkdir -p "$BACKUP_DIR"
    cp -r "$WEB_ROOT" "$BACKUP_DIR/backup_$TIMESTAMP"
    echo -e "${GREEN}[OK] Backup created: $BACKUP_DIR/backup_$TIMESTAMP${NC}"
fi

# Deploy
echo -e "${YELLOW}[INFO] Deploying to $WEB_ROOT...${NC}"
mkdir -p "$WEB_ROOT"
rm -rf "$WEB_ROOT"/*
cp -r dist/* "$WEB_ROOT/"

# Set permissions
chown -R www-data:www-data "$WEB_ROOT"
chmod -R 755 "$WEB_ROOT"

echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}  Deployment Complete!${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo "Deployed to: $WEB_ROOT"
echo "Backup saved to: $BACKUP_DIR"
echo ""
echo "Next steps:"
echo "  1. Ensure Nginx/Apache is configured"
echo "  2. Test the website"
echo "  3. Check logs if needed"
echo ""
