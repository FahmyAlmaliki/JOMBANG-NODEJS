# 🚀 Nginx Deployment - Cheat Sheet

## ⚡ TERCEPAT - Auto Install (Recommended)

```bash
# Di server Proxmox (setelah upload project)
chmod +x install-nginx.sh
sudo ./install-nginx.sh
```

✅ Script otomatis install Node.js, Nginx, build, dan deploy!

---

## 📋 Manual Deployment - Quick Steps

### 1. Upload ke Server
```bash
# Dari Windows (PowerShell)
scp -r "C:\Users\Acer\OneDrive - Universitas Brawijaya\Documents\jombang\coba_jombang" user@IP-SERVER:/home/user/
```

### 2. Install Requirements
```bash
# Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Nginx
sudo apt install nginx -y
sudo systemctl start nginx
```

### 3. Build & Deploy
```bash
cd /home/user/coba_jombang
npm install
npm run build
sudo cp -r dist/* /var/www/html/weather-dashboard/
sudo chown -R www-data:www-data /var/www/html/weather-dashboard
```

### 4. Configure Nginx
```bash
# Copy config
sudo cp nginx.conf /etc/nginx/sites-available/weather-dashboard

# Edit server_name (ganti dengan IP Anda)
sudo nano /etc/nginx/sites-available/weather-dashboard

# Enable & reload
sudo ln -s /etc/nginx/sites-available/weather-dashboard /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 5. Access
```
http://IP-SERVER-ANDA
```

---

## 🔄 Update Dashboard

```bash
cd /home/user/coba_jombang
git pull                                          # jika dari git
npm run build
sudo cp -r dist/* /var/www/html/weather-dashboard/
sudo systemctl reload nginx
```

Atau gunakan script:
```bash
sudo ./deploy.sh
```

---

## 🔧 Nginx Commands

```bash
# Test config
sudo nginx -t

# Reload (no downtime)
sudo systemctl reload nginx

# Restart
sudo systemctl restart nginx

# Status
sudo systemctl status nginx

# View logs
sudo tail -f /var/log/nginx/weather-dashboard-error.log
```

---

## 📍 Important Paths

```
Source:          /home/user/coba_jombang/
Web Root:        /var/www/html/weather-dashboard/
Nginx Config:    /etc/nginx/sites-available/weather-dashboard
Logs:            /var/log/nginx/weather-dashboard-*.log
```

---

## 🐛 Quick Fixes

### Dashboard tidak muncul?
```bash
sudo cp -r dist/* /var/www/html/weather-dashboard/
sudo systemctl reload nginx
```

### Permission error?
```bash
sudo chown -R www-data:www-data /var/www/html/weather-dashboard
sudo chmod -R 755 /var/www/html/weather-dashboard
```

### Nginx error?
```bash
sudo nginx -t                    # cek error
sudo tail -f /var/log/nginx/error.log
```

### Port 80 conflict?
```bash
sudo systemctl stop apache2      # jika ada apache
sudo netstat -tlnp | grep :80   # cek siapa pakai port 80
```

---

## 📖 Full Documentation

- **NGINX_GUIDE.md** - Panduan lengkap dengan troubleshooting
- **DEPLOYMENT.md** - General deployment info
- **QUICK_START.md** - Quick reference all methods

---

**Happy Deploying! 🎉**
