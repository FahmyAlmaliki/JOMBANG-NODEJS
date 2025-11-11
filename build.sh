#!/bin/bash

# Weather Monitoring Dashboard - Build Script for Production
echo "========================================="
echo "  Building Weather Monitoring Dashboard"
echo "========================================="
echo ""

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo "[INFO] Installing dependencies..."
    npm install
    echo ""
fi

# Build for production
echo "[INFO] Building for production..."
npm run build

echo ""
echo "========================================="
echo "  Build Complete!"
echo "========================================="
echo ""
echo "Output directory: dist/"
echo ""
echo "Next steps:"
echo "  1. Copy 'dist/' folder to your web server"
echo "  2. Configure Nginx/Apache to serve from dist/"
echo ""
echo "Example Nginx config:"
echo "  root /var/www/html/weather-dashboard/dist;"
echo "  index index.html;"
echo ""
