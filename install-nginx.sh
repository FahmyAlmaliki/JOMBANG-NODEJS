#!/bin/bash

# =============================================================================
# Weather Monitoring Dashboard - Nginx Deployment Script
# =============================================================================
# Script ini akan otomatis:
# 1. Install Node.js (jika belum ada)
# 2. Install Nginx (jika belum ada)
# 3. Build project
# 4. Configure Nginx
# 5. Deploy ke /var/www/html/weather-dashboard
# =============================================================================

set -e  # Exit on error

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR=$(pwd)
WEB_ROOT="/var/www/html/weather-dashboard"
NGINX_SITE="weather-dashboard"
BACKUP_DIR="/var/backups/weather-dashboard"

echo -e "${BLUE}=============================================${NC}"
echo -e "${BLUE}  Weather Dashboard - Nginx Deployment${NC}"
echo -e "${BLUE}=============================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}[ERROR] Please run as root (sudo)${NC}"
    exit 1
fi

# Step 1: Check and install Node.js
echo -e "${YELLOW}[1/6] Checking Node.js...${NC}"
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}Node.js not found. Installing...${NC}"
    curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
    apt-get install -y nodejs
    echo -e "${GREEN}✓ Node.js installed${NC}"
else
    echo -e "${GREEN}✓ Node.js already installed: $(node --version)${NC}"
fi

# Step 2: Check and install Nginx
echo -e "${YELLOW}[2/6] Checking Nginx...${NC}"
if ! command -v nginx &> /dev/null; then
    echo -e "${YELLOW}Nginx not found. Installing...${NC}"
    apt-get update
    apt-get install -y nginx
    systemctl enable nginx
    systemctl start nginx
    echo -e "${GREEN}✓ Nginx installed${NC}"
else
    echo -e "${GREEN}✓ Nginx already installed${NC}"
fi

# Step 3: Install npm dependencies
echo -e "${YELLOW}[3/6] Installing dependencies...${NC}"
if [ ! -d "node_modules" ]; then
    npm install
fi
echo -e "${GREEN}✓ Dependencies installed${NC}"

# Step 4: Build project
echo -e "${YELLOW}[4/6] Building project...${NC}"
npm run build

if [ ! -d "dist" ]; then
    echo -e "${RED}[ERROR] Build failed! dist/ folder not found${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Build successful${NC}"

# Step 5: Backup existing deployment
if [ -d "$WEB_ROOT" ]; then
    echo -e "${YELLOW}[5/6] Creating backup...${NC}"
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    mkdir -p "$BACKUP_DIR"
    cp -r "$WEB_ROOT" "$BACKUP_DIR/backup_$TIMESTAMP"
    echo -e "${GREEN}✓ Backup created: $BACKUP_DIR/backup_$TIMESTAMP${NC}"
else
    echo -e "${YELLOW}[5/6] No existing deployment to backup${NC}"
fi

# Step 6: Deploy files
echo -e "${YELLOW}[6/6] Deploying to $WEB_ROOT...${NC}"
mkdir -p "$WEB_ROOT"
rm -rf "$WEB_ROOT"/*
cp -r dist/* "$WEB_ROOT/"

# Set correct permissions
chown -R www-data:www-data "$WEB_ROOT"
chmod -R 755 "$WEB_ROOT"

echo -e "${GREEN}✓ Files deployed${NC}"

# Configure Nginx (if config file exists)
if [ -f "nginx.conf" ]; then
    echo ""
    echo -e "${YELLOW}Nginx configuration found!${NC}"
    echo -e "${YELLOW}Do you want to configure Nginx now? (y/n)${NC}"
    read -r response
    
    if [[ "$response" =~ ^[Yy]$ ]]; then
        # Backup existing nginx config if exists
        if [ -f "/etc/nginx/sites-available/$NGINX_SITE" ]; then
            cp "/etc/nginx/sites-available/$NGINX_SITE" "/etc/nginx/sites-available/${NGINX_SITE}.backup"
        fi
        
        # Copy nginx config
        cp nginx.conf "/etc/nginx/sites-available/$NGINX_SITE"
        
        # Enable site if not already enabled
        if [ ! -L "/etc/nginx/sites-enabled/$NGINX_SITE" ]; then
            ln -s "/etc/nginx/sites-available/$NGINX_SITE" "/etc/nginx/sites-enabled/"
        fi
        
        # Test nginx config
        echo -e "${YELLOW}Testing Nginx configuration...${NC}"
        if nginx -t; then
            echo -e "${GREEN}✓ Nginx configuration valid${NC}"
            systemctl reload nginx
            echo -e "${GREEN}✓ Nginx reloaded${NC}"
        else
            echo -e "${RED}[ERROR] Nginx configuration invalid!${NC}"
            echo -e "${YELLOW}Restoring backup...${NC}"
            if [ -f "/etc/nginx/sites-available/${NGINX_SITE}.backup" ]; then
                mv "/etc/nginx/sites-available/${NGINX_SITE}.backup" "/etc/nginx/sites-available/$NGINX_SITE"
                systemctl reload nginx
            fi
            exit 1
        fi
    else
        echo -e "${YELLOW}Skipping Nginx configuration${NC}"
        echo -e "${YELLOW}Configure manually later using nginx.conf${NC}"
    fi
fi

# Summary
echo ""
echo -e "${GREEN}=============================================${NC}"
echo -e "${GREEN}  Deployment Complete! ✓${NC}"
echo -e "${GREEN}=============================================${NC}"
echo ""
echo -e "Dashboard deployed to: ${BLUE}$WEB_ROOT${NC}"
echo ""
echo -e "Access your dashboard at:"
echo -e "  • ${BLUE}http://localhost${NC}"
echo -e "  • ${BLUE}http://$(hostname -I | awk '{print $1}')${NC}"
echo ""
echo -e "Nginx status: ${BLUE}$(systemctl is-active nginx)${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo -e "  1. Edit server_name in /etc/nginx/sites-available/$NGINX_SITE"
echo -e "  2. Update Grafana URL in config.min.js if needed"
echo -e "  3. Test the dashboard in browser"
echo ""
echo -e "${YELLOW}Useful commands:${NC}"
echo -e "  • Check status: ${BLUE}sudo systemctl status nginx${NC}"
echo -e "  • View logs: ${BLUE}sudo tail -f /var/log/nginx/weather-dashboard-error.log${NC}"
echo -e "  • Restart Nginx: ${BLUE}sudo systemctl restart nginx${NC}"
echo ""
