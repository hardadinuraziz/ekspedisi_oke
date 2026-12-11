# UI/UX Blueprint — Marketplace Logistik Sarana Hijau

Dokumen ini merancang arsitektur pengalaman pengguna (UX) dan sistem antarmuka (UI) untuk **Sarana Hijau**, platform ekspedisi logistik berbasis **Hybrid Marketplace** yang berfokus pada pengiriman **hasil kebun/tani** (komoditas panen, bibit, benih, pupuk, sarpras) sekaligus mendukung **pengiriman umum**.

---

## 1. Identitas Visual & Design System

Palet warna dan karakter visual diturunkan langsung dari identitas presentasi *Sarana Hijau* agar konsisten, modern, mudah dibaca di lapangan (cahaya matahari kebun), serta membedakan tiga peran utama dengan jelas.

| Token | Hex | Penggunaan Utama |
| :--- | :--- | :--- |
| **Forest Slate** | `#1B2A22` | Header gelap, navigasi utama Admin, kontras tinggi teks judul |
| **Primary Leaf Green** | `#1E6B45` | Aksi utama (CTA), identitas peran **Customer**, status aktif/sukses |
| **Sage Green** | `#4B8B64` | Ikon sekunder, badge kategori pertanian, elemen ilustrasi |
| **Soft Mint Canvas** | `#F4F8F5` | Latar belakang aplikasi yang bersih dan sejuk di mata |
| **Harvest Gold** | `#D29C4A` | Identitas peran **Vendor / Driver**, highlight penawaran & peringatan khusus muatan |
| **Control Slate Blue** | `#3D7098` | Identitas peran **Admin Sarana Hijau**, kontrol hybrid & verifikasi |
| **Surface White** | `#FFFFFF` | Kartu konten dengan border halus `#E2EAE5` |

### Prinsip Desain Lapangan (Agri-Logistics UX)
1. **High-Contrast Outdoor Readability**: Driver dan petani sering mengoperasikan aplikasi di kebun atau pasar induk dengan cahaya terang; gunakan kontras teks tinggi, tombol sentuh minimal `44×44px`, dan label status berkode warna + ikon.
2. **Progressive Disclosure pada Form Muatan**: Input teknis pertanian (berat, tinggi, ventilasi, akses jalan kebun) dikelompokkan dalam *chip* pilihan cepat agar tidak membebani pengguna.
3. **Transparansi Hybrid**: Customer melihat estimasi harga & perbandingan vendor secara jelas, sementara Admin memiliki panel intervensi cepat untuk kasus khusus (akses jalan sulit, muatan mudah rusak, atau penyesuaian armada).

---

## 2. Arsitektur Ekosistem & 3 Peran Utama

```mermaid
flowchart TD
    C["Customer (Petani / Pengepul / Pembeli)"] -->|"Buat order, pilih armada/vendor, bayar, pantau"| P["Platform Hybrid Sarana Hijau"]
    P -->|"Bursa order, penugasan, navigasi, e-POD"| V["Vendor / Driver (Mitra Armada)"]
    P -->|"Verifikasi, kontrol hybrid, biaya & margin"| A["Admin Sarana Hijau (Control Tower)"]
    V -->|"Serah terima & bukti digital"| R["Penerima Barang (Konfirmasi e-POD)"]
    R -.->|"Status selesai & rating"| C
```

---

## 3. Alur Pemesanan End-to-End (6 Tahap)

```mermaid
flowchart LR
    S1["1. Buat Order & Detail Muatan Tani"] --> S2["2. Auto Pricing & Rekomendasi Armada"]
    S2 --> S3["3. Pilih Armada / Komparasi Vendor"]
    S3 --> S4["4. Konfirmasi Vendor / Kontrol Hybrid Admin"]
    S4 --> S5["5. Pickup (Foto) & Live Tracking"]
    S5 --> S6["6. e-POD, Dokumen & Penyelesaian"]
```

---

## 4. Peta Layar (Screen Map) & Fitur Pembeda

### A. Aplikasi Customer (Mobile — Petani, Pengepul, Distributor)
- **Beranda**: Switch cepat `Pengiriman Pertanian` vs `Pengiriman Umum`, kartu tracking aktif, dan pintasan jenis komoditas (Hasil Kebun, Bibit/Benih, Pupuk/Sarpras).
- **Form Order Bertahap (3 Langkah)**:
  1. *Rute & Akses Jalan*: Titik jemput kebun, fitur **Multi-stop** (jemput dari beberapa lahan/pengepul), tujuan, jadwal (`Sekarang` / `Terjadwal`), serta indikator **Kondisi Akses Jalan** (Jalan Tanah/Kebun, Jalan Desa Sempit, Aspal Utama).
  2. *Detail Barang Pertanian*: Jenis komoditas, jumlah/berat (kg), dimensi & tinggi muatan (penting untuk bibit/pohon), kebutuhan penanganan khusus (**Ventilasi Udara**, **Terpal Pelindung**, **Pendingin/Suhu**, **Bantuan Bongkar Muat**), dan jenis packing (keranjang plastik, karung, krat kayu).
  3. *Rekomendasi Armada & Komparasi Vendor*: Sistem merekomendasikan armada paling aman berdasarkan berat, tinggi, ventilasi, dan akses jalan, lalu menampilkan daftar penawaran vendor (harga, lokasi pool, rating, pengalaman angkut hasil tani).
- **Live Tracking & Komunikasi**: Peta rute real-time, status 6 tahap, indikator keamanan muatan, **Chat langsung dengan Driver**, dan akses dokumen (DO, Surat Jalan, Foto Pickup, e-POD).
- **Konfirmasi & Rating**: Verifikasi penerimaan barang dan penilaian performa driver/vendor.

### B. Aplikasi Vendor / Driver (Mobile — Mitra Armada)
- **Dashboard Ketersediaan**: Toggle status `Online / Tersedia`, lokasi pool saat ini, dan ringkasan penghasilan.
- **Bursa Order (Job Board & Bidding)**: Daftar order masuk sesuai wilayah layanan, lengkap dengan tag kebutuhan pertanian (`Ventilasi`, `Akses Kebun`) dan tombol terima tugas atau kirim penawaran harga.
- **Eksekusi Pengiriman & e-POD**: Panduan langkah demi langkah mulai dari *Menuju Lokasi Jemput* → *Unggah Foto Pickup & Surat Jalan* → *Dalam Perjalanan* → *Serah Terima & e-POD Digital* (foto kondisi barang tiba, catatan susut/kesegaran, tanda tangan penerima).
- **Manajemen Armada**: Daftar kendaraan, spesifikasi bak/perlindungan (terpal, ventilasi, rak bibit), dan status verifikasi.

### C. Admin Sarana Hijau (Web Control Tower — Hybrid Operations)
- **Monitoring Order & Hybrid Dispatch**: Tabel semua pengiriman real-time dengan filter *Perlu Intervensi Admin*, kemampuan *assign/override* vendor, dan pengecekan kelengkapan dokumen (DO, Surat Jalan, Foto Pickup, e-POD, Berita Acara).
- **Monitoring Biaya & Margin**: Pencatatan transparan **Harga Modal (Vendor)**, **Harga Jual (Customer)**, **Biaya Tambahan** (tol, kuli bongkar, terpal ekstra), dan **Margin Keuntungan** per order.
- **Database Vendor per Wilayah**: Pengelompokan vendor berdasarkan area layanan, lokasi pool, jangkauan rute, spesialisasi muatan pertanian, serta alur verifikasi mitra baru.

---

## 5. Rencana Pengembangan Bertahap (Sesuai Slide 10)
1. **Fase 1 — Alur Pengguna Inti**: Customer booking, Vendor/Driver eksekusi, dan Admin monitoring.
2. **Fase 2 — Master Data**: Armada, database vendor per wilayah, matriks tarif, dan katalog karakteristik barang pertanian.
3. **Fase 3 — Pemesanan & Penawaran**: Form detail muatan, rekomendasi armada, komparasi penawaran vendor, dan persetujuan hybrid.
4. **Fase 4 — Kontrol Pengiriman**: Live tracking, chat terintegrasi, notifikasi, dan e-POD/dokumen digital.
5. **Fase 5 — Manajemen Transaksi**: Monitoring harga modal, harga jual, biaya tambahan, dan laporan margin operasional.
