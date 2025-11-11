# 🌤️ Weather Monitoring Dashboard - Jombang

Real-time Weather Monitoring Dashboard menggunakan Vite untuk Stasiun Cuaca Jombang.

## 🚀 Fitur

- ⚡ **Vite** - Build tool modern yang super cepat
- 📊 **Real-time Monitoring** - Data cuaca terkini dari Grafana
- 🎨 **Modern UI** - Desain responsif dengan gradient dan animasi
- 🔄 **Auto-refresh** - Pembaruan otomatis setiap 5 menit
- 📱 **Responsive** - Tampilan optimal di berbagai perangkat

## 📦 Development (Local)

### Prerequisites

- Node.js versi 18 atau lebih tinggi
- npm atau yarn

### Langkah Instalasi

1. Clone repository atau download project
2. Buka terminal di folder project
3. Install dependencies:

```bash
npm install
```

## 🚀 Production Deployment (Nginx)

Untuk deploy ke server Proxmox dengan Nginx:

### Quick Deploy (Otomatis)
```bash
chmod +x install-nginx.sh
sudo ./install-nginx.sh
```

### Manual Deploy
Lihat panduan lengkap di **[NGINX_GUIDE.md](NGINX_GUIDE.md)**

**Files untuk deployment:**
- `install-nginx.sh` - Script auto-install & deploy
- `build.sh` - Build script
- `deploy.sh` - Deploy script  
- `nginx.conf` - Nginx configuration
- `NGINX_GUIDE.md` - Panduan lengkap Nginx deployment

## 🎯 Cara Menjalankan

### Mode Development

Jalankan development server dengan hot reload:

```bash
npm run dev
```

Dashboard akan otomatis terbuka di browser pada `http://localhost:3000`

### Mode Development dengan Network Access

Untuk mengakses dari perangkat lain di jaringan yang sama:

```bash
npm run host
```

### Build untuk Production

Build project untuk production:

```bash
npm run build
```

File hasil build akan tersimpan di folder `dist/`

### Preview Build Production

Preview hasil build production:

```bash
npm run preview
```

## 📊 Panel Monitoring

Dashboard menampilkan 6 panel utama:

1. 💧 **Curah Hujan** - Monitoring intensitas curah hujan
2. 🌡️ **Tekanan Udara** - Monitoring tekanan atmosfer
3. 💦 **Kelembaban** - Monitoring kelembaban udara relatif
4. 🌡️ **Suhu Temperatur** - Monitoring suhu udara
5. 💨 **Kecepatan Angin** - Monitoring kecepatan angin
6. 🧭 **Arah Angin** - Monitoring arah angin

## ⚙️ Konfigurasi

Konfigurasi Grafana tersimpan di `config.min.js`. Untuk mengubah konfigurasi:

- Base URL Grafana
- Dashboard ID
- Panel IDs
- Tema (dark/light)
- Time range
- Refresh interval

## 🛠️ Teknologi

- **Vite** - Frontend build tool
- **Vanilla JavaScript** - Tidak ada framework, pure JS
- **CSS3** - Modern styling dengan custom properties
- **Grafana** - Data visualization dan monitoring

## 📁 Struktur Project

```
coba_jombang/
├── index.html          # HTML utama
├── main.js             # Entry point JavaScript (Vite)
├── style.css           # Styling
├── config.min.js       # Konfigurasi Grafana
├── vite.config.js      # Konfigurasi Vite
├── package.json        # Dependencies dan scripts
└── README.md           # Dokumentasi
```

## 🌐 Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## 📝 License

MIT

## 👨‍💻 Author

Jombang Weather Station Team

---

Made with ❤️ using Vite
