# 📱 Project Mobile **PBL**

## 👥 Kelompok 1

| **Nama**                      | **NIM**    | **Deskripsi Jobdesk**                                                                                                                                       |
| ----------------------------- | ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Atabik Mutawakilalallah       | 2341720090 | Dashboard & kelola keuangan                                                                                                                                 |
| Rafi Ody Prasetyo             | 2341720180 | Manajemen Broadcast & Kegiatan, Aktivitas Log, Pesan Warga                                                                                                  |
| Dio Andika Pradana Mulia Tama | 2341720098 | Authentication (Login RBAC dan Register), CRUD Data Warga, CRUD Data Rumah, CRUD Data Keluarga, Kegiatan dan Broadcast, Manajemen Pengguna, Produk (Rating) |
| Adani Salsabila               | 2341720180 | Mutasi Keluarga dan perbaikan overflow                                                                                                                      |

## Penerapan Jobsheet (Codelab)

1. Kamera
   - Fitur search produk batik by image (marketplace)
2. State Management
   - CRUD Data Warga
   - Authentication
3. Pemrograman Asynchronous
   - Hampir seluruh interaksi dengan data eksternal menggunakan konsep ini agar aplikasi tidak _freeze_. Misal di `lib/services/` dan `lib/main.dart`.
4. Streams
   - CRUD Data Rumah
   - CRUD Data Keluarga
5. Persistensi Data
   - **Remote Persistence (Cloud Database - Supabase)**: Data utama seperti data warga (`warga_service.dart`), data rumah (`rumah_service.dart`), transaksi keuangan, dan produk marketplace disimpan secara permanen di server Supabase.
   - **Local Persistence (Device Storage - SharedPreferences)**: File `lib/services/shared_preferences_session.dart` dan `lib/examples/shared_preferences_examples.dart` menunjukkan penggunaan penyimpanan lokal untuk menyimpan token sesi login atau preferensi pengguna agar tidak hilang saat aplikasi ditutup.
6. Restful API
   - Interaksi dengan server sudah mengikuti standar arsitektur REST. Pada file service seperti `lib/services/kegiatan_service.dart` atau `lib/services/marketplace_service.dart`, setiap panggilan `.select()` (GET), `.insert()` (POST), `.update()` (PUT/PATCH), dan `.delete()` (DELETE) adalah implementasi dari protokol RESTful API yang disediakan otomatis oleh Supabase SDK.

---

<!-- ## Tampilan

### Login & Register

<img src="img/login.gif" alt="Manajemen Kegiatan" width="20%">

### Logout

<img src="img/logout.gif" alt="Manajemen Kegiatan" width="20%">

### Data Warga & Rumah

<img src="img/warga.gif" alt="Manajemen Kegiatan" width="20%">

<img src="img/rumah.gif" alt="Manajemen Kegiatan" width="20%">

### Keluarga

<img src="img/keluarga.gif" alt="Manajemen Kegiatan" width="20%">

### Penerimaan Warga

<img src="img/penerimaan_warga.gif" alt="Manajemen Kegiatan" width="20%">

### Manajemen Kegiatan

<img src="img/kegiatan.gif" alt="Manajemen Kegiatan" width="20%">

### Manajemen Broadcast

<img src="img/broadcast.gif" alt="Manajemen Broadcast" width="20%">

### Aktivitas Log

<img src="img/log.gif" alt="Log" width="20%">

### Pesan Warga

<img src="img/aspirasi.gif" alt="Pesan Warga" width="20%">

### Manajemen Pengguna

<img src="img/daftar_pengguna.gif" alt="Pesan Warga" width="20%">
<img src="img/tambah_pengguna.gif" alt="Pesan Warga" width="20%">

### Mutasi Warga

<img src="img/mutasi_keluarga.gif" alt="Pesan Warga" width="20%">

### Chanel Transfer

<img src="img/chanel_transfer.gif" alt="Pesan Warga" width="20%">
### Dashboard Keuangan
<img src="img/dashboard1.png" alt="Pesan Warga" width="20%">

### Dashboard Kegiatan

<img src="img/dashboard2.png" alt="Pesan Warga" width="20%">

### Dashboard Kependudukan

<img src="img/dashboard3.png" alt="Pesan Warga" width="20%">

### Laporan Keuangan Pemasukan

<img src="img/keuangan1.png" alt="Pesan Warga" width="20%">

### Laporan Keuangan Pengeluaran

<img src="img/keuangan2.png" alt="Pesan Warga" width="20%">

### Cetak Laporan

<img src="img/keuangan3.png" alt="Pesan Warga" width="20%"> -->
