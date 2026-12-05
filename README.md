# Echo Bot — Asisten Q&A Sistem Otomasi Fail-Safe ESP32-S3

**Echo Bot** adalah aplikasi chatbot Q&A (backend PHP + frontend Flutter multi-platform) untuk menjawab pertanyaan seputar sistem otomasi fail-safe kualitas udara dan pencahayaan adaptif berbasis **ESP32-S3**.

Sistem ini terdiri dari dua komponen utama:
1. **Backend API (`echobot/`)** — Server REST sederhana berbasis PHP (`index.php`, `funcs.php`, `data.json`) yang mencocokkan pertanyaan pengguna dengan basis pengetahuan JSON.
2. **Frontend Client (`echobot_client/`)** — Aplikasi Flutter (Web, Android, Desktop) dengan splash screen beranimasi, tema gelap/terang, tombol pertanyaan cepat, indikator status koneksi, serta modal info & preferensi.

---

## Daftar Isi
- [Arsitektur & Alur Kerja](#arsitektur--alur-kerja)
- [Struktur Direktori](#struktur-direktori)
- [Prasyarat](#prasyarat)
- [Menjalankan Backend (`echobot/`)](#menjalankan-backend-echobot)
- [Menjalankan Frontend (`echobot_client/`)](#menjalankan-frontend-echobot_client)
- [Akses dari HP (Jaringan Wi-Fi / LAN)](#akses-dari-hp-jaringan-wi-fi--lan)
- [Dokumentasi API Backend](#dokumentasi-api-backend)
- [Basis Pengetahuan & Logika Pencocokan](#basis-pengetahuan--logika-pencocokan)
- [Pengujian](#pengujian)
- [Pemecahan Masalah (Troubleshooting)](#pemecahan-masalah-troubleshooting)

---

## Arsitektur & Alur Kerja

```
┌──────────────────────────┐        GET /index.php?key=...&input=...        ┌──────────────────────────┐
│   Echo Bot Client        │ ─────────────────────────────────────────────► │   PHP Backend (echobot/) │
│   (Flutter Web / Mobile) │ ◄───────────────────────────────────────────── │   index.php + funcs.php  │
└──────────────────────────┘        JSON {timestamp, message, response}     └────────────┬─────────────┘
                                                                                         │ membaca
                                                                                         ▼
                                                                             ┌──────────────────────────┐
                                                                             │   data.json (33 entri)   │
                                                                             └──────────────────────────┘
```

1. Saat aplikasi dibuka, `SplashScreen` menampilkan logo dan animasi selama 2,4 detik sebelum berpindah ke `ChatScreen`.
2. `ChatScreen` otomatis menentukan URL endpoint melalui `AbotConfig.defaults()` dan memeriksa koneksi ke backend dengan mengirim input `'halo'`.
3. Saat pengguna mengirim pertanyaan (ketik manual atau lewat kartu/chip pertanyaan cepat), `AbotService.sendMessage()` mengirim HTTP `GET` dengan parameter `key` dan `input` (timeout 10 detik).
4. `echobot/index.php` memvalidasi method, parameter, dan API key (`qna-st407`), lalu memanggil `get_response()` di `echobot/funcs.php` untuk memilih jawaban terbaik dari `echobot/data.json`.

---

## Struktur Direktori

```text
D:\EcoBot\
├── README.md                          # Dokumentasi utama proyek Echo Bot
├── echobot\                           # Backend PHP API & basis pengetahuan
│   ├── index.php                      # Endpoint HTTP GET (CORS, validasi, JSON output)
│   ├── funcs.php                      # Normalisasi teks, tokenisasi, dan pencocokan skor
│   ├── data.json                      # Basis pengetahuan Q&A (33 entri pola & variasi jawaban)
│   ├── test.php                       # Klien uji CLI interaktif (php test.php)
│   └── README.md                      # Dokumentasi teknis khusus backend
└── echobot_client\                    # Frontend Flutter (Web, Android, Windows, dll.)
    ├── lib\
    │   ├── main.dart                  # Entry point (AbotApp), tema terang/gelap, routing splash -> chat
    │   ├── config\
    │   │   └── abot_config.dart       # Preset endpoint & pemilihan URL otomatis per platform
    │   ├── models\
    │   │   └── chat_message.dart      # Model ChatMessage & enum MessageSender (user/bot/error)
    │   ├── services\
    │   │   └── abot_service.dart      # Klien HTTP (AbotService, AbotResponse, AbotException)
    │   ├── screens\
    │   │   ├── splash_screen.dart     # Splash screen beranimasi ("Echo Bot")
    │   │   └── chat_screen.dart       # Halaman utama percakapan, quick prompt strip, & composer
    │   └── widgets\
    │       ├── ecobot_logo.dart       # Widget logo (assets/logo/logo.png + fallback ikon)
    │       ├── welcome_hero.dart      # Tampilan sambutan & 6 kartu pertanyaan awal
    │       ├── chat_bubble.dart       # Gelembung pesan user/bot/error, salin teks, & coba lagi
    │       ├── typing_indicator.dart  # Animasi indikator mengetik tiga titik
    │       └── settings_sheet.dart    # Modal Info & Preferensi (cek koneksi, tema, quick bar)
    ├── assets\logo\
    │   ├── logo.png                   # Aset logo aplikasi
    │   └── README.txt                 # Petunjuk penggantian file logo
    ├── web\
    │   ├── index.html                 # Konfigurasi halaman web (<title>Echo Bot</title>)
    │   └── manifest.json              # Manifest PWA ("Echo Bot")
    ├── android\app\src\main\
    │   └── AndroidManifest.xml        # Permission INTERNET, cleartext traffic, label "Echo Bot"
    ├── test\
    │   └── widget_test.dart           # Unit & widget test (AbotService, ChatScreen, SplashScreen)
    ├── pubspec.yaml                   # Dependensi Flutter (http: ^1.6.0, cupertino_icons: ^1.0.8)
    └── README.md                      # Dokumentasi khusus frontend Flutter
```

---

## Prasyarat

- **PHP 8.x** (teruji pada PHP 8.3.37 CLI/built-in server; menggunakan fungsi `str_contains()` dari PHP 8+)
- **Flutter SDK** & **Dart SDK** (`^3.12.2` sesuai `echobot_client/pubspec.yaml`)
- **Browser modern** / perangkat Android untuk melihat tampilan client

---

## Menjalankan Backend (`echobot/`)

Untuk penggunaan lokal di PC saja:

```powershell
php -S localhost:8000 -t D:\EcoBot\echobot
```

Untuk bisa diakses dari perangkat lain di jaringan Wi-Fi yang sama (HP, emulator, dll.), bind ke `0.0.0.0`:

```powershell
php -S 0.0.0.0:8000 -t D:\EcoBot\echobot
```

Uji endpoint backend:

```powershell
curl "http://localhost:8000/index.php?key=qna-st407&input=apa%20itu%20echo%20bot"
```

---

## Menjalankan Frontend (`echobot_client/`)

### 1. Mode Development (Desktop / Browser PC)

```powershell
cd D:\EcoBot\echobot_client
flutter pub get
flutter run -d chrome
```

### 2. Build Web & Jalankan Static Server

```powershell
cd D:\EcoBot\echobot_client
flutter build web --no-pub
php -S 0.0.0.0:8080 -t D:\EcoBot\echobot_client\build\web
```

Lalu buka `http://localhost:8080` di browser PC.

---

## Akses dari HP (Jaringan Wi-Fi / LAN)

`AbotConfig.defaults()` di [abot_config.dart](file:///D:/EcoBot/echobot_client/lib/config/abot_config.dart#L39-L55) mendeteksi host web secara otomatis saat berjalan di browser (`kIsWeb`):

```dart
endpointUrl: '$scheme://${Uri.base.host}:8000/index.php'
```

Artinya, jika Anda membuka web client lewat IP LAN laptop (misalnya `http://<IP-LAPTOP>:8080`), frontend otomatis mengirim request API ke `http://<IP-LAPTOP>:8000/index.php`.

### Langkah-langkah:
1. Pastikan **PC/laptop dan HP berada di jaringan Wi-Fi yang sama**.
2. Cek IPv4 lokal PC dengan menjalankan `ipconfig` di PowerShell/CMD (lihat bagian `Wireless LAN adapter Wi-Fi` → `IPv4 Address`, contoh: `192.168.100.117`).
3. Jalankan server backend pada `0.0.0.0:8000`:
   ```powershell
   php -S 0.0.0.0:8000 -t D:\EcoBot\echobot
   ```
4. Jalankan server web frontend pada `0.0.0.0:8080`:
   ```powershell
   php -S 0.0.0.0:8080 -t D:\EcoBot\echobot_client\build\web
   ```
5. Buka browser di HP dan kunjungi:
   ```text
   http://<IP-LAPTOP>:8080
   ```
   *(Contoh: `http://192.168.100.117:8080`)*

---

## Dokumentasi API Backend

- **URL**: `GET /index.php`
- **CORS**: Mengizinkan `Access-Control-Allow-Origin: *`, method `GET, OPTIONS`, dan header `Content-Type`.

### Parameter Query

| Parameter | Wajib | Keterangan |
|---|---|---|
| `key` | Ya | API key autentikasi. Nilai default di `index.php`: `qna-st407` |
| `input` | Ya | Teks pertanyaan pengguna |

### Contoh Respons Sukses (`200 OK`)

```json
{
  "timestamp": "2026-12-05 03:37:54",
  "message": "OK",
  "input": "apa itu echo bot",
  "response": "Echo Bot adalah sistem otomasi fail-safe kualitas udara dan pencahayaan adaptif berbasis ESP32-S3 yang terintegrasi dengan dashboard real-time."
}
```

### Kode Respons Error

| HTTP Status | `message` | Penyebab |
|---|---|---|
| `204` | *(kosong)* | Preflight `OPTIONS` |
| `400` | `Missing required parameters: 'key' and 'input'.` | Parameter `key` atau `input` tidak dikirim |
| `401` | `API Key is not valid.` | Nilai `key` tidak cocok dengan `$_API_KEY` |
| `405` | `Method not allowed. Use GET.` | Request memakai method selain `GET` / `OPTIONS` |
| `500` | `Failed to load knowledge base.` | File `data.json` gagal dibaca atau format JSON tidak valid |

---

## Basis Pengetahuan & Logika Pencocokan

### 1. Format `echobot/data.json`
Berisi 33 entri Q&A seputar sapaan dan topik sistem ESP32-S3 (cara kerja fail-safe, ambang batas MQ-135 & LDR, lampu adaptif, pemetaan GPIO, sensor DHT11, OLED SSD1306, aktuator relay/servo/buzzer, arsitektur dual-core, sinkronisasi Firebase, mode offline Wi-Fi, asisten AI/suara, batasan sistem, skenario uji, dan estimasi biaya komponen).

Setiap entri berbentuk:
```json
{
  "input": "apa itu echo bot",
  "response": [
    "Variasi jawaban 1...",
    "Variasi jawaban 2..."
  ]
}
```

### 2. Algoritma Pencocokan (`echobot/funcs.php`)
- `normalize($input)`: ubah ke huruf kecil, hapus seluruh spasi (`\s+`), serta hapus tanda baca `.`, `,`, `?`, `!`.
- `tokenize_meaningful($text)`: menyatukan istilah teknis (`mq-135` → `mq135`, `esp32-s3` → `esp32s3`, `fail-safe` → `failsafe`, `wi-fi` → `wifi`, `ssd-1306` → `ssd1306`), membuang stopword bahasa Indonesia dan token < 2 karakter.
- `get_response($input, $qna)`:
  - Menghitung `similar_text()` (persentase kemiripan karakter) dan jumlah token yang cocok (`$matchedCount`, termasuk pencocokan substring untuk token minimal 4 karakter).
  - Jika kemiripan teks `>= 72.0%`, skor = `$simscore + ($matchedCount * 5.0)`.
  - Jika tidak, tetapi ada token bermakna yang cocok dengan cakupan input `>= 40%` atau minimal `2` token cocok, skor dihitung dari bobot cakupan token + `similar_text()`.
  - Jika skor tertinggi `< 60.0` (di luar topik), bot mengembalikan salah satu pesan fallback dari `get_out_of_context_response()`.

---

## Pengujian

### 1. Uji Widget & Service Flutter
```powershell
cd D:\EcoBot\echobot_client
flutter test --no-pub
```
Mencakup 5 skenario di [widget_test.dart](file:///D:/EcoBot/echobot_client/test/widget_test.dart):
- Pengiriman `GET` dengan `key` & `input` serta parsing respons `200`.
- Penanganan `AbotException` saat API key salah (`401`).
- Alur sambutan `ChatScreen` hingga mengirim prompt dan menerima balasan.
- Animasi `SplashScreen` menampilkan logo, teks `Echo Bot`, dan memanggil `onFinished`.
- Pembukaan modal `Info & Preferensi Echo Bot` yang ramah pengguna.

### 2. Uji CLI Backend PHP
```powershell
cd D:\EcoBot\echobot
php test.php
```
Ketik pertanyaan di terminal untuk menguji pencocokan `data.json` secara langsung; ketik `/exit` untuk keluar.

---

## Pemecahan Masalah (Troubleshooting)

- **HP tidak bisa membuka `http://<IP-LAPTOP>:8080`:**
  - Pastikan kedua server dijalankan dengan host `0.0.0.0` (bukan `localhost` atau `127.0.0.1`).
  - Pastikan HP dan PC berada pada jaringan Wi-Fi yang sama (bukan jaringan tamu/AP isolation).
  - Izinkan `php.exe` atau port TCP `8000` dan `8080` pada **Windows Defender Firewall** untuk profil jaringan yang aktif (Private/Public).
- **Tampilan web terbuka, tetapi status di AppBar `Offline`:**
  - Pastikan backend PHP juga berjalan di port `8000` pada `0.0.0.0:8000`.
  - Buka modal **Info & Preferensi Echo Bot** (ikon `i` di kanan atas) lalu tekan **Cek Ulang**.
- **Logo tidak muncul / menampilkan ikon fallback:**
  - Pastikan file `echobot_client/assets/logo/logo.png` tersedia dan terdaftar pada `pubspec.yaml` (`assets: - assets/logo/`).
