# Tersambung ke backend (tahap 1 + 2)

## Menjalankan di Chrome
1. Nyalakan backend (`docker compose up -d` di folder ecohome-backend). Cek: http://localhost:3000/api/v1/health
2. `CORS_ORIGINS=http://localhost:8080` di `.env` backend (nilai bawaan).
3. Di folder proyek Flutter ini:
   ```
   flutter pub get
   flutter run -d chrome --web-port 8080
   ```
   Alamat API lain: `--dart-define=API_BASE=http://alamat:3000/api/v1` (emulator Android: `http://10.0.2.2:3000/api/v1`).
4. Masuk dengan tombol akun demo (backend perlu di-seed `SEED_DEMO_DATA=true`) atau daftar akun baru.

## Yang sudah tersambung
**Tahap 1:** login/daftar/keluar/sesi/profil, produk, checkout (harga, ongkir, stok di server), riwayat pesanan, pembayaran (simulasi lewat backend mock).

**Tahap 2:**
- Penjual: kelola produk (tambah/ubah/aktif-nonaktif/hapus, **unggah foto**), pesanan masuk dan ubah status (server memvalidasi urutan), dashboard, laporan
- Pesanan pembeli otomatis muncul di akun penjual (COD langsung, online setelah dibayar)
- Pengajuan jadi penjual (keputusan oleh admin di server)
- Catatan produksi, feedback, progres belajar (tersimpan per akun)

## Menyetujui pengajuan penjual (peran admin)
Tombol "simulasi admin" di app dihapus. Sekarang admin memutuskan lewat API. PowerShell:
```powershell
$api = "http://localhost:3000/api/v1"
$t = (Invoke-RestMethod -Method Post -Uri "$api/auth/login" -ContentType "application/json" -Body '{"email":"admin@ecohome.id","password":"PASSWORD_ADMIN"}').accessToken
$h = @{ Authorization = "Bearer $t" }
Invoke-RestMethod -Uri "$api/admin/seller-applications?status=menunggu" -Headers $h        # lihat antrean, salin "id"
Invoke-RestMethod -Method Patch -Uri "$api/admin/seller-applications/ID_PENGAJUAN/decision" -Headers $h -ContentType "application/json" -Body '{"approve":true}'
```
Lalu di app tekan "Periksa status". Untuk menolak: `{"approve":false,"note":"alasan"}`.

## Yang berubah di versi ini (frontend `capstone-main` + backend baru)
- **Ulasan produk** tersambung: daftar di detail produk (`GET /products/:id/reviews`), kirim dari Riwayat Transaksi (`POST /products/:id/reviews`), tombol "Beri ulasan" hilang untuk yang sudah diulas (`GET /reviews/mine`). Rating rata-rata dihitung server.
- **Pengajuan penjual**: jenis penjual (`sellerType`), nama toko opsional (kosong = nama pemilik akun), foto opsional maks 3 (diunggah ke `/uploads`).
- **Kompos saja**: kategori produk dan jenis produksi hanya `Kompos`; katalog contoh p2, p3, p6 diganti produk kompos lewat migrasi database.
- Logika stok dan pemecahan pesanan yang di frontend baru ada di memori (`adjustStock`, `createFromBuyerOrder`) **tidak dipakai lagi**, karena server yang mengerjakannya (atomik, aman dari balapan stok). Tes lama di `test/ecohome_logic_test.dart` untuk logika itu diganti.
- Detektor foto kompos (TFLite) tetap berjalan di HP; di web otomatis dilewati.

## Belum tersambung
- Foto catatan produksi dan tangkapan layar feedback belum diunggah (server hanya menyimpan penanda).
- Pembayaran Midtrans sungguhan (masih lewat layar simulasi + backend mock).

## Berkas yang diubah (tahap 2)
`core/api/{api_config,api_client}.dart` (unggah gambar), `models/{seller_order,seller_application,production_record,app_feedback}.dart` (fromJson),
`data/product_repository.dart`, `features/seller/*` (controller, dashboard, orders, detail, products, form),
`features/account/{auth_controller,seller_application_screen}.dart`, `features/production_log/*`, `features/feedback/*`, `features/production/learning_progress.dart`

## Sebelum rilis
Token ke `flutter_secure_storage`, hapus akun demo di `auth_controller.dart`, pakai HTTPS.
