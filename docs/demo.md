# Demo integrasi Item

Gunakan akun uji yang sama di Flutter dan situs PWS. Pilih penanda nama unik agar barang demo mudah ditemukan kembali.

1. Buat barang di situs web dengan kategori aktif dan skor layak sewa. Buka katalog Flutter atau tarik untuk menyegarkan daftar. Cari nama barang dan cocokkan kategori, harga, serta grade.
2. Buka detail di Flutter, pilih **Edit Barang**, lalu ubah deskripsi dan harga. Buka ulang detail di situs web dan cocokkan kedua nilai.
3. Buat barang kedua dari Flutter tanpa foto. Buka katalog situs web dan periksa barang tersebut.
4. Tambahkan foto dari Flutter dengan kamera atau galeri. Buka ulang detail di kedua klien. Catat status HTTP dari URL gambar bila foto gagal tampil.
5. Login dengan akun lain dan pastikan aksi Edit dan Hapus hanya tersedia untuk pemilik. Uji konfirmasi hapus pada barang demo tanpa pesanan aktif. Jika memakai fixture dengan pesanan aktif, pastikan pesan penolakan server tampil.
6. Matikan koneksi, muat ulang katalog, lalu pulihkan koneksi dan pilih **Coba lagi**. Coba pencarian tanpa hasil dan akses Barang Saya setelah logout.
