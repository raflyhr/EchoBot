# echobot_client — Frontend Flutter Echo Bot

Aplikasi klien Flutter untuk **Echo Bot Assistant** yang terhubung ke backend PHP `echobot` (`index.php`). Mendukung platform **Web**, **Android**, dan **Desktop** dengan tampilan adaptif (mode gelap monokrom & mode terang hijau).

---

## Fitur Utama

- **Splash Screen Beranimasi** ([splash_screen.dart](file:///D:/EcoBot/echobot_client/lib/screens/splash_screen.dart)): Menampilkan logo dengan efek pulse ring, teks gradien `Echo Bot`, dan progress bar berdurasi 2,4 detik.
- **Tampilan Sambutan & Prompt Cepat** ([welcome_hero.dart](file:///D:/EcoBot/echobot_client/lib/widgets/welcome_hero.dart)):
  - 6 kartu pertanyaan awal (`Apa itu Echo Bot?`, `Fungsi DHT11?`, `Fungsi OLED?`, `Servo & relay?`, `Kenapa dual-core?`, `Asisten AI?`).
  - Strip 8 saran pertanyaan cepat di atas kolom input (`composerQuickPrompts`) yang bisa disembunyikan/ditampilkan.
- **Layar Percakapan** ([chat_screen.dart](file:///D:/EcoBot/echobot_client/lib/screens/chat_screen.dart)):
  - Indikator status koneksi real-time di AppBar (`Terhubung`, `Memeriksa...`, `Offline`).
  - Tombol toggle mode gelap/terang, toggle bar pertanyaan cepat, bersihkan chat, dan modal info.
  - Indikator mengetik animasi tiga titik ([typing_indicator.dart](file:///D:/EcoBot/echobot_client/lib/widgets/typing_indicator.dart)).
- **Gelembung Pesan Interaktif** ([chat_bubble.dart](file:///D:/EcoBot/echobot_client/lib/widgets/chat_bubble.dart)):
  - Dukungan salin teks (long-press / tombol `Salin`), timestamp lokal + server, serta tombol `Coba lagi` jika pesan gagal terkirim.
- **Modal Info & Preferensi** ([settings_sheet.dart](file:///D:/EcoBot/echobot_client/lib/widgets/settings_sheet.dart)):
  - Cek ulang koneksi asisten, ubah tema gelap/terang, toggle pertanyaan cepat, daftar topik bantuan, dan hapus riwayat chat.

---

## Konfigurasi Endpoint (`AbotConfig`)

Diatur pada [abot_config.dart](file:///D:/EcoBot/echobot_client/lib/config/abot_config.dart):

- **API Key default**: `qna-st407`
- **Pemilihan URL otomatis (`AbotConfig.defaults()`)**:
  - **Flutter Web (`kIsWeb`)**: Menggunakan `${Uri.base.scheme}://${Uri.base.host}:8000/index.php` (mengikuti alamat host tempat web diakses, sehingga otomatis bekerja lewat `localhost` maupun IP LAN dari HP).
  - **Android (non-web)**: `http://10.0.2.2:8000/index.php` (untuk Android Emulator).
  - **Platform lain (Desktop)**: `http://localhost:8000/index.php`.

Preset yang tersedia di `AbotConfig.presets`:
- `http://localhost:8000/index.php` (PHP Built-in)
- `http://localhost/echobot/index.php` (Laragon / Apache)
- `http://10.0.2.2:8000/index.php` (Android Emulator)

---

## Dependensi

Dari [pubspec.yaml](file:///D:/EcoBot/echobot_client/pubspec.yaml):
- `flutter` SDK (Dart `^3.12.2`)
- `http: ^1.6.0`
- `cupertino_icons: ^1.0.8`
- `flutter_lints: ^6.0.0` (dev)

---

## Perintah Umum

```powershell
cd D:\EcoBot\echobot_client

# Install dependensi
flutter pub get

# Jalankan unit & widget tests
flutter test --no-pub

# Jalankan di Chrome (dev)
flutter run -d chrome

# Build versi web produksi
flutter build web --no-pub
```

Untuk membuka hasil build web dari HP di jaringan Wi-Fi yang sama:

```powershell
php -S 0.0.0.0:8080 -t D:\EcoBot\echobot_client\build\web
```

Pastikan backend PHP juga aktif di `0.0.0.0:8000`.
