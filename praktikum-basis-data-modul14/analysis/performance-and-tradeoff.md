# Analisis Performa Query, Transaksi, dan Trade-Off DBMS — Modul 14

## 1. Perbandingan Hasil Optimisasi Query (`EXPLAIN`)

| Indikator | Sebelum Optimisasi | Sesudah Optimisasi |
| :--- | :--- | :--- |
| **Query** | `SELECT * FROM transaksi t JOIN pembayaran p ON t.id_transaksi = p.id_transaksi JOIN staf_umkm s ON t.id_staf = s.id_staf WHERE p.status_pembayaran = 'Lunas' ORDER BY t.total_transaksi DESC;` | `SELECT s.id_staf, s.nama_staf, COUNT(t.id_transaksi) AS jumlah_transaksi, SUM(t.total_transaksi) AS total_omzet FROM transaksi t JOIN pembayaran p ON t.id_transaksi = p.id_transaksi JOIN staf_umkm s ON t.id_staf = s.id_staf WHERE p.status_pembayaran = 'Lunas' GROUP BY s.id_staf, s.nama_staf ORDER BY total_omzet DESC;` |
| **Access type** | `p: ALL` (Full Table Scan pada `pembayaran`), `t: eq_ref`, `s: eq_ref` | `p: ref` (Index Lookup pada `pembayaran`), `t: eq_ref`, `s: eq_ref` |
| **Indeks digunakan** | `p: NULL` (belum ada indeks pada `status_pembayaran`), `t: PRIMARY`, `s: PRIMARY` | `p: idx_pembayaran_status` (terdaftar pada `possible_keys` & dipilih di `key`), `t: PRIMARY / fk_transaksi_staf`, `s: PRIMARY` |
| **Estimasi rows** | Memeriksa 100% baris pada tabel `pembayaran` (seluruh baris dipindai tanpa filter indeks) | Hanya memeriksa baris `pembayaran` yang memenuhi status `'Lunas'` (estimasi baris dipindai turun ~40%) |
| **Extra** | `p: Using where; Using filesort` | `p: Using index condition; Using temporary; Using filesort` |
| **Kesimpulan** | Kueri awal menarik seluruh kolom (`SELECT *`, termasuk kolom sensitif pada `staf_umkm`) dan melakukan pemindaian penuh (`type: ALL`) pada tabel `pembayaran` tanpa indeks filter. | Kueri menjadi jauh lebih ringkas dan melakukan agregasi (`COUNT` dan `SUM`) langsung di tingkat basis data. Penambahan indeks `idx_pembayaran_status` mengubah metode akses dari `ALL` menjadi `ref` dan memangkas transfer data yang tidak perlu. |

---

## 2. Pengujian Transaksi ACID (`START TRANSACTION`, `COMMIT`, `ROLLBACK`)

| Skenario | Operasi | Ringkasan Pengujian & Hasil Verifikasi |
| :--- | :--- | :--- |
| **Transaksi Berhasil** | `UPDATE` + `COMMIT` | Memperbarui `status_pembayaran` menjadi `'Lunas'` dan `metode_bayar` menjadi `'QRIS'` pada `PB002`. Setelah `COMMIT`, perubahan tersimpan permanen di tabel `pembayaran` (*Durability*). |
| **Transaksi Dibatalkan** | `UPDATE` + `ROLLBACK` | Mengubah `total_transaksi` pada `TR005` menjadi nominal salah (`9999999`) di dalam blok transaksi, lalu menjalankan `ROLLBACK`. Nilai `total_transaksi` kembali utuh ke kondisi semula (`95000`). |
| **Transaksi Multi-Operasi** | `INSERT` + `INSERT` + `UPDATE` + `COMMIT` | Mencatat transaksi baru (`TR006`), pembayaran (`PB006`), dan mengurangi `jumlah_stok` pada `stok_gudang` (`SK001`) dalam satu blok transaksi. Ketiga perubahan tersimpan secara atomik (*Atomicity* & *Consistency*). |

---

## 3. Evaluasi DBMS Tambahan (MySQL vs MongoDB)

| Aspek | Hasil Analisis Kelompok 8 (BizNusa Optima) |
| :--- | :--- |
| **Workload yang ditangani** | Pembacaan riwayat transaksi terpadu yang dominan baca (*read-heavy*) dan pencarian multi-kriteria secara *real-time* pada koleksi `transaksi` di MongoDB (`db_biznusa`), meliputi penyaringan transaksi berdasarkan ID staf kasir (`staf.id_staf`) dan status pelunasan (`pembayaran.status_pembayaran`), serta agregasi rekapitulasi omzet per staf. |
| **Keunggulan DBMS (MongoDB)** | MongoDB menyimpan satu kesatuan data transaksi, rincian pembayaran, dan identitas ringkas staf dalam satu dokumen BSON utuh (*embedded document*), sehingga seluruh informasi terbaca dalam satu kali akses (*single document read*) tanpa `JOIN` 3 tabel. Didukung *Compound Index* berbasis B-Tree (`idx_staf_status_pembayaran`) pada *nested field*, *Aggregation Pipeline* native (`$match`, `$group`, `$sort`), serta pemangkasan ukuran transfer data lewat *projection*. |
| **Keterbatasan DBMS (MongoDB)** | Tidak menyediakan validasi *Foreign Key constraint* otomatis antar-koleksi maupun transaksi relasional multi-tabel seketat MySQL InnoDB; pola denormalisasi (*embedding*) menimbulkan redundansi atribut `nama_staf` di setiap dokumen transaksi; memerlukan mekanisme sinkronisasi saat data master staf di MySQL berubah; serta membutuhkan ruang simpan dan memori RAM (*WiredTiger cache*) yang lebih besar. |
| **Data yang tetap di MySQL** | Data transaksional, master, operasional harian, dan kredensial sensitif pada database `db_biznusa` (storage engine InnoDB), meliputi data pemilik usaha (`owner_umkm`), data lengkap staf dan kredensial akun (`staf_umkm`), persediaan barang (`stok_gudang`), catatan kehadiran harian (`absensi`), keluhan pelanggan (`aduan_pelanggan`), serta pencatatan kasir POS *real-time*. |
| **Alasan pembagian data** | Menerapkan arsitektur *Polyglot Persistence* sesuai karakteristik beban kerja proyek **BizNusa Optima**: MySQL (InnoDB) bertindak sebagai *Primary Source of Truth* (OLTP) yang menjamin integritas referensial (`PK`/`FK`) dan konsistensi transaksi ACID penuh pada operasional kasir serta stok, sedangkan MongoDB bertindak sebagai *Read-Optimized Document Store* untuk mempercepat pelaporan riwayat transaksi dan rekapitulasi omzet tanpa beban `JOIN` multi-tabel. |
