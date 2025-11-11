# 🚀 Panduan Deploy dengan Nginx di Proxmox

## 📋 Yang Anda Butuhkan

- Server Proxmox dengan OS Linux (Ubuntu/Debian)
- Akses SSH ke server
- User dengan sudo privileges

---

## ⚡ CARA TERCEPAT (Otomatis)

Upload semua file ke server, lalu jalankan:

```bash
chmod +x install-nginx.sh
sudo ./install-nginx.sh
```

Script akan otomatis:
- ✅ Install Node.js
- ✅ Install Nginx
- ✅ Build project
- ✅ Deploy ke /var/www/html/weather-dashboard
- ✅ Configure Nginx

**Selesai!** Buka browser: `http://IP-SERVER-ANDA`

---

## 📝 CARA MANUAL (Step-by-Step)

### Step 1: Upload Project ke Server

#### Opsi A: Upload via SCP (dari Windows)
```powershell
# Dari PowerShell di Windows
scp -r "C:\Users\Acer\OneDrive - Universitas Brawijaya\Documents\jombang\coba_jombang" user@IP-SERVER:/home/user/
```

#### Opsi B: Clone dari Git
```bash
# Di server Proxmox
cd /home/user/
git clone https://github.com/FahmyAlmaliki/weather_web_jombang.git
cd weather_web_jombang/coba_jombang
```

### Step 2: Install Node.js

```bash
# Update package list
sudo apt update

# Install Node.js 20
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# Verifikasi
node --version
npm --version
```

### Step 3: Install Nginx

```bash
# Install Nginx
sudo apt install nginx -y

# Start dan enable Nginx
sudo systemctl start nginx
sudo systemctl enable nginx

# Cek status
sudo systemctl status nginx
```

### Step 4: Build Project

```bash
# Masuk ke folder project
cd /home/user/coba_jombang

# Install dependencies
npm install

# Build untuk production
npm run build
```

Atau gunakan script:
```bash
chmod +x build.sh
./build.sh
```

### Step 5: Deploy Files

```bash
# Buat folder web root
sudo mkdir -p /var/www/html/weather-dashboard

# Copy file hasil build
sudo cp -r dist/* /var/www/html/weather-dashboard/

# Set permissions
sudo chown -R www-data:www-data /var/www/html/weather-dashboard
sudo chmod -R 755 /var/www/html/weather-dashboard
```

### Step 6: Configure Nginx

#### A. Copy dan edit file konfigurasi:

```bash
# Copy file config
sudo cp nginx.conf /etc/nginx/sites-available/weather-dashboard

# Edit dan sesuaikan server_name dengan IP/domain Anda
sudo nano /etc/nginx/sites-available/weather-dashboard
```

Ganti baris ini:
```nginx
server_name weather.yourdomain.com;
```

Menjadi (ganti dengan IP server Anda):
```nginx
server_name 10.39.30.123;  # atau domain Anda
```

#### B. Enable site:

```bash
# Buat symlink
sudo ln -s /etc/nginx/sites-available/weather-dashboard /etc/nginx/sites-enabled/

# Test konfigurasi
sudo nginx -t

# Jika OK, reload Nginx
sudo systemctl reload nginx
```

### Step 7: Test Dashboard

Buka browser dan akses:
```
http://IP-SERVER-ANDA
```

Contoh: `http://10.39.30.123`

---

## 🔧 Konfigurasi Nginx - Detail

### Lokasi File:
```
/etc/nginx/sites-available/weather-dashboard  # File konfigurasi
/etc/nginx/sites-enabled/weather-dashboard    # Symlink (enable)
```

### Struktur Konfigurasi:

```nginx
server {
    listen 80;                                    # Port HTTP
    server_name 10.39.30.123;                     # IP atau domain Anda
    
    root /var/www/html/weather-dashboard;         # Lokasi files
    index index.html;
    
    # Logging
    access_log /var/log/nginx/weather-dashboard-access.log;
    error_log /var/log/nginx/weather-dashboard-error.log;
    
    # Gzip compression (untuk performa)
    gzip on;
    gzip_types text/plain text/css text/javascript application/javascript;
    
    # Cache static files
    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
    
    # Main location
    location / {
        try_files $uri $uri/ /index.html;
    }
}
```

---

## 🔄 Update Dashboard (Jika Ada Perubahan)

```bash
# 1. Masuk ke folder project
cd /home/user/coba_jombang

# 2. Pull changes (jika dari git)
git pull

# 3. Rebuild
npm run build

# 4. Deploy ulang
sudo cp -r dist/* /var/www/html/weather-dashboard/

# 5. Clear cache (optional)
sudo systemctl reload nginx
```

Atau gunakan script otomatis:
```bash
sudo ./deploy.sh
```

---

## 📊 Monitoring & Logs

### Cek Status Nginx:
```bash
sudo systemctl status nginx
```

### View Logs:
```bash
# Error logs
sudo tail -f /var/log/nginx/weather-dashboard-error.log

# Access logs
sudo tail -f /var/log/nginx/weather-dashboard-access.log

# Real-time combined
sudo tail -f /var/log/nginx/weather-dashboard-*.log
```

### Perintah Nginx Penting:

```bash
# Test konfigurasi
sudo nginx -t

# Reload (soft restart, no downtime)
sudo systemctl reload nginx

# Restart (hard restart)
sudo systemctl restart nginx

# Stop
sudo systemctl stop nginx

# Start
sudo systemctl start nginx

# Enable auto-start on boot
sudo systemctl enable nginx
```

---

## 🐛 Troubleshooting

### 1. Dashboard tidak muncul (404 Not Found)

**Cek file ada:**
```bash
ls -la /var/www/html/weather-dashboard/
```

**Harus ada:**
- index.html
- assets/ folder
- config.min.js

**Solusi:**
```bash
sudo cp -r dist/* /var/www/html/weather-dashboard/
sudo systemctl reload nginx
```

### 2. Permission Denied

```bash
# Fix permissions
sudo chown -R www-data:www-data /var/www/html/weather-dashboard
sudo chmod -R 755 /var/www/html/weather-dashboard
```

### 3. Nginx tidak start / Error

```bash
# Cek error detail
sudo nginx -t
sudo journalctl -u nginx -n 50

# Cek port conflict
sudo netstat -tlnp | grep :80

# Jika ada Apache, stop dulu
sudo systemctl stop apache2
```

### 4. Dashboard muncul tapi data Grafana tidak keluar

**Cek di browser console (F12):**
- Error CORS? → Grafana server harus allow CORS
- Error 404? → Cek URL Grafana di config.min.js
- Timeout? → Cek network/firewall

**Test koneksi Grafana dari server:**
```bash
curl -I http://10.39.30.123:3000
```

### 5. Port 80 sudah digunakan

**Cek apa yang pakai port 80:**
```bash
sudo netstat -tlnp | grep :80
```

**Solusi:**
- Stop service yang konflik
- Atau ganti port Nginx ke 8080

Edit nginx.conf:
```nginx
listen 8080;  # ganti dari 80
```

---

## 🔒 Security (Recommended)

### 1. Firewall

```bash
# Install UFW
sudo apt install ufw -y

# Allow SSH (PENTING! Jangan lupa ini)
sudo ufw allow ssh

# Allow HTTP
sudo ufw allow 'Nginx Full'

# Enable firewall
sudo ufw enable

# Cek status
sudo ufw status
```

### 2. SSL/HTTPS dengan Let's Encrypt (Optional)

```bash
# Install certbot
sudo apt install certbot python3-certbot-nginx -y

# Obtain SSL certificate
sudo certbot --nginx -d weather.yourdomain.com

# Auto-renew akan jalan otomatis
# Test renewal:
sudo certbot renew --dry-run
```

---

## 📍 Path & Lokasi Penting

```
Project Source:
/home/user/coba_jombang/

Web Root (Production):
/var/www/html/weather-dashboard/

Nginx Config:
/etc/nginx/sites-available/weather-dashboard
/etc/nginx/sites-enabled/weather-dashboard

Logs:
/var/log/nginx/weather-dashboard-access.log
/var/log/nginx/weather-dashboard-error.log

Backup:
/var/backups/weather-dashboard/
```

---

## ✅ Checklist Deployment

- [ ] Node.js terinstall
- [ ] Nginx terinstall dan running
- [ ] Project sudah di-upload ke server
- [ ] Dependencies terinstall (`npm install`)
- [ ] Project sudah di-build (`npm run build`)
- [ ] Files sudah di-copy ke `/var/www/html/weather-dashboard/`
- [ ] Permissions sudah diset (www-data:www-data)
- [ ] Nginx config sudah dicopy dan diedit
- [ ] Nginx config sudah di-test (`nginx -t`)
- [ ] Nginx sudah di-reload
- [ ] Dashboard bisa diakses di browser
- [ ] Data Grafana muncul dengan benar

---

## 🎯 Quick Commands Reference

```bash
# Build
npm run build

# Deploy
sudo cp -r dist/* /var/www/html/weather-dashboard/

# Reload Nginx
sudo systemctl reload nginx

# View logs
sudo tail -f /var/log/nginx/weather-dashboard-error.log

# Test config
sudo nginx -t

# Check status
sudo systemctl status nginx
```

---

## 📞 Need Help?

1. Cek logs: `sudo tail -f /var/log/nginx/weather-dashboard-error.log`
2. Test Nginx config: `sudo nginx -t`
3. Cek browser console (F12) untuk JavaScript errors
4. Verify files: `ls -la /var/www/html/weather-dashboard/`

---

**Selamat! Dashboard sudah siap di Proxmox! 🎉**
