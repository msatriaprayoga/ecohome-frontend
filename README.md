# EcoHome

Aplikasi marketplace Flutter untuk produk olahan sampah organik (kompos) dengan sisi pembeli dan penjual. Ditujukan untuk ibu rumah tangga dan pelaku usaha kecil. Proyek capstone.

> Status: **prototipe**. Semua data disimpan di memori dan hilang saat aplikasi ditutup. Pembayaran masih simulasi. Belum ada backend.

## Fitur

**Pembeli**
- Katalog, pencarian, urut harga/rating, detail produk
- Keranjang dan checkout (alamat, kurir, metode bayar, catatan penjual)
- Alur pembayaran simulasi (transfer bank, e-wallet, QRIS, COD)
- Riwayat transaksi dan status pesanan
- Ulasan dan rating produk setelah pesanan selesai
- Panduan mengolah sampah, catatan produksi, EcoBot, feedback aplikasi

**Penjual / mitra**
- Pendaftaran mudah (tanpa toko atau izin usaha), verifikasi simulasi
- Tambah/ubah produk dengan foto, kelola stok
- Pesanan masuk, ubah status, laporan penjualan
- Stok berkurang saat pesanan dibuat dan kembali saat dibatalkan

## Struktur folder

```
lib/
├── core/        tema, widget bersama, utilitas
├── data/        data contoh dan ProductRepository
├── models/      model data (produk, pesanan, ulasan, dll.)
├── features/    satu folder per fitur (account, cart, seller, reviews, ...)
└── navigation/  navigasi utama
test/            unit test dasar
```

State memakai `ChangeNotifier` singleton (misalnya `OrderController.instance`).

## Menjalankan

```
flutter pub get
flutter run          # pilih perangkat
flutter analyze
flutter test
```

Android/iOS memerlukan izin kamera dan galeri (sudah diatur untuk `image_picker`).

## Rencana berikutnya

- Backend dan database (misalnya Firebase)
- Midtrans Snap sungguhan. Server Key harus disimpan di backend, bukan di aplikasi
- Panel admin berbasis web
- Notifikasi status pesanan