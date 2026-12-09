# SEWALAYAN MOBILE 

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
| **Asmiranda Ghina Winandari** | `25006564882` | **User & Profile** |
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

Mengelola data barang yang disewakan: melihat katalog, mencari, memfilter, melihat detail, menambah, mengubah, dan menghapus barang.

**Pembagian kerja**
- **Model & parsing data:** `Item` (`Item.fromJson`), harga Decimal-string dari DRF, 5 skor kondisi, koordinat, normalisasi URL gambar (`resolveMediaUrl`).
- **Skor & grade kondisi:** 5 skor (fungsi, fisik, keamanan, kelengkapan, kebersihan); pratinjau grade di form, grade resmi dari server.
- **Service API:** `ItemService` (daftar, detail, tambah/ubah JSON dan multipart foto, hapus, kategori).
- **State management:** `ItemProvider` (Provider/`ChangeNotifier`), penanganan request basi, sesi habis (401), dan pesan error.
- **Infrastruktur bersama:** `ApiClient`, `ApiException`, `config.dart`, `routes.dart`. [hapus baris ini jika dikerjakan orang lain]
- **Adapter:** `ItemToRentalItem` agar data barang bisa dipakai modul Rental.
- **Layar:** Katalog, Detail Barang, Form Tambah/Ubah Barang.
- **Peta lokasi:** OpenStreetMap di halaman detail.

### 03 // Rental
**Owner:** Faeiz Faiza Fasha (`2506602196`)

Mengelola alur penyewaan barang di aplikasi mobile dari tahap pengajuan hingga selesai, meliputi pemilihan tanggal sewa, kalkulasi total biaya, pemantauan riwayat penyewaan, serta pengelolaan status rental (`Pending`, `Accepted`, `Active`, `Completed`, dan `Cancelled`).

### 04 // Review and Report
**Owner:** Lavida Yuthiana Faizah (`2506605941`)

Mengelola sistem ulasan dan pelaporan pengguna. Penyewa dapat memberikan rating (`1–5`) serta menambah, mengubah, atau menghapus ulasan pada pesanan yang telah selesai; ulasan dan rata-rata rating ditampilkan pada detail barang. Pengguna juga dapat melaporkan barang atau pengguna bermasalah dari detail pesanan—barang terkait akan dinonaktifkan sementara hingga ditinjau admin untuk ditandai, diblokir pengguna terlapornya, atau diaktifkan kembali.

---

## 🔐 Access Roles

| Jenis Pengguna | Hak akses pada modul Item |
|---|---|
| Pengguna (belum login) | Melihat katalog dan detail barang |
| User | Semua hak pengunjung, menyewa barang, menambah barang, serta mengubah dan menghapus barang miliknya sendiri |
| Admin | Mengelola data platform dan memoderasi laporan; dilakukan lewat situs web [cek apakah Admin punya fitur di mobile] |

---

## Integrasi mobile dan PWS



---

## Public API
- [OpenStreetMap](https://www.openstreetmap.org)

---

## Build Android

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --release --dart-define=API_BASE_URL=https://faeiz-faiza-sewalayan.pws.cs.ui.ac.id
```

---

## AI Disclosure: 

- Modul Item (Jordan Manaksak Hutahaean, 2506532580)
- Alat yang digunakan: Claude (Anthropic)
- Bentuk penggunaan:
  1. Digunakan untuk memahami alur Provider/`ChangeNotifier`, integrasi Flutter dengan DRF, autentikasi token, dan penanganan error HTTP.
  2. Digunakan untuk meninjau kode service, provider, dan layar untuk mencari potensi bug (race condition, penanganan sesi 401, pemetaan error) serta risiko integrasi dengan backend.
  3. Digunakan untuk menelusuri penyebab foto yang tersimpan tetapi tidak tampil di server PWS.
  4. Digunakan untuk membantu menyusun kerangka README.
