# SEWALAYAN MOBILE // FLUTTER CLIENT

> **Peer-to-Peer Sustainable Rental Platform — Conscious Shopping & Sustainable Living**

**Sewalayan Mobile** adalah aplikasi klien mobile multiplatform berbasis **Flutter** untuk ekosistem sewa-menyewa barang antar-pengguna **Sewalayan**. Platform ini mendorong pola konsumsi yang lebih bijak dengan memungkinkan pengguna menyewakan barang yang jarang terpakai sekaligus menyewa barang milik pengguna lain—mengurangi pemborosan akibat pembelian barang sesekali sekaligus membuka peluang penghasilan tambahan bagi pemilik barang.

---

## 📱 Mobile Scope & Architecture Overview

Aplikasi ini dirancang sebagai klien mobile untuk alur utama **Sewalayan** dengan pemisahan fitur per modul agar pengembangan paralel antaranggota tim tetap terukur dan minim konflik:

* **Modular Feature Structure:** Setiap modul dipisahkan ke dalam struktur fitur masing-masing di bawah direktori `lib/` agar mudah dirawat dan dikembangkan bertahap.
* **Core Navigation & Shared UI:** Navigasi antar-halaman dan komponen antarmuka bersama dikelola secara terpusat untuk menjaga konsistensi alur pengguna di perangkat mobile.
* **Backend & API Integration:** Terhubung dengan layanan backend / REST API **Sewalayan** untuk sinkronisasi data autentikasi, katalog barang, proses penyewaan, serta ulasan dan pelaporan.

---

## 👥 Engineering Roster (PBP-E-10)

| Nama | NPM | Tanggung Jawab Modul |
| :--- | :--- | :--- |
| **Asmiranda Ghina Winandari** | `25066564882` | **User & Profile** |
| **Jordan Manaksak Hutahaean** | `2506532580` | **Item** |
| **Faeiz Faiza Fasha** | `2506602196` | **Rental** |
| **Lavida Yuthiana Faizah** | `2506605941` | **Review and Report** |

---

## 🧩 Core Modules

### 01 // User & Profile
**Owner:** Asmiranda Ghina Winandari (`25006564882`)

Mengelola autentikasi dan profil pengguna pada aplikasi mobile, mencakup registrasi, login, dan logout, serta pembuatan dan pembaruan data profil seperti nama, foto, bio, lokasi, dan kontak dengan pembatasan akses sesuai hak pengguna.

### 02 // Item
**Owner:** Jordan Manaksak Hutahaean (`2506532580`)

Mengelola seluruh data barang yang disewakan melalui antarmuka mobile—mulai dari menambah, melihat, mengubah, hingga menghapus barang. Mendukung pencarian serta penyaringan berdasarkan kategori, harga, kondisi, dan lokasi, serta integrasi layanan lokasi untuk informasi barang.

### 03 // Rental
**Owner:** Faeiz Faiza Fasha (`2506602196`)

Mengelola alur penyewaan barang di aplikasi mobile dari tahap pengajuan hingga selesai, meliputi pemilihan tanggal sewa, kalkulasi total biaya, pemantauan riwayat penyewaan, serta pengelolaan status rental (`Pending`, `Accepted`, `Active`, `Completed`, dan `Cancelled`).

### 04 // Review and Report
**Owner:** Lavida Yuthiana Faizah (`2506605941`)

Mengelola sistem ulasan dan pelaporan pengguna. Penyewa dapat memberikan rating (`1–5`) serta menambah, mengubah, atau menghapus ulasan pada pesanan yang telah selesai; ulasan dan rata-rata rating ditampilkan pada detail barang. Pengguna juga dapat melaporkan barang atau pengguna bermasalah dari detail pesanan—barang terkait akan dinonaktifkan sementara hingga ditinjau admin untuk ditandai, diblokir pengguna terlapornya, atau diaktifkan kembali.

---

## 🔐 Access Roles

* **User:** Dapat menyewakan barang, mencari dan menyewa barang milik pengguna lain, mengelola profil, menjalankan alur penyewaan, memberikan ulasan, serta mengajukan laporan atas barang atau pengguna yang bermasalah.
* **Admin:** Bertugas mengelola data platform, memantau dan memproses laporan pengguna, serta melakukan moderasi konten atau akun yang melanggar aturan demi menjaga keamanan dan kenyamanan ekosistem **Sewalayan**.

---

## Desain & Video Promosi

- **Desain Figma:** [Figma Sewalayan](https://www.figma.com/design/qP4DU0WQfFvmYW4L7eyNNU/SEWALAYAN?node-id=0-1)
- **Video Promosi:** [Video Promosi Sewalayan](https://drive.google.com/drive/folders/1DeN5J_ZhlKDWdpsKr4FCbu8u6emah-fg?usp=sharing)

---

## Integrasi mobile dan PWS

Flutter menggunakan Django REST Framework di [PWS Sewalayan](https://faeiz-faiza-sewalayan.pws.cs.ui.ac.id). Pengguna publik dapat membaca katalog dan detail. Aksi milik pengguna memakai token dari `POST /api/v1/auth/token/`. Pilihan kategori berasal dari `GET /api/v1/categories/`. Katalog dan situs web membaca data barang dari backend yang sama. Pembuatan memakai `POST /api/v1/items/`, sedangkan pembaruan dan penghapusan memakai `PATCH` dan `DELETE /api/v1/items/{id}/`. Foto opsional dikirim sebagai multipart. Django memvalidasi hak pemilik dan menghitung grade final.

- [Wireframe sementara modul Item](docs/item-wireframe.html)
- [Skrip demo integrasi web dan Flutter](docs/demo.md)
- [Halaman GitHub Releases](https://github.com/PBP-E-10/sewalayan_mobile/releases)

## Build Android

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://faeiz-faiza-sewalayan.pws.cs.ui.ac.id
```

APK lokal berada di `build/app/outputs/flutter-apk/app-release.apk`. Workflow `android` di `bitrise.yml` menyimpan APK sebagai `sewalayan.apk` pada tab artefak build.

## Pengembangan di Chrome

Jalankan `flutter run -d chrome` dari branch `refactor/item-ui-use-api`.
Server dev Flutter meneruskan permintaan `/api/v1/` ke PWS melalui
`web_dev_config.yaml`, sehingga Chrome mengakses API dari origin yang sama
dengan aplikasi. Gunakan konfigurasi default ini saat menguji PWS di Chrome.
`BASE_URL` atau `API_BASE_URL` mengarahkan aplikasi langsung ke backend pilihanmu.
Untuk hosting Flutter Web di produksi, backend atau reverse proxy hosting perlu
mendukung origin situs web tersebut.
