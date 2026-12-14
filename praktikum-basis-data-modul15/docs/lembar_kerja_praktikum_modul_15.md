# Lembar Kerja Praktikum

## Identitas Proyek Kelompok

| Komponen | Keterangan |
| :--- | :--- |
| **Kelompok** | Kelompok 8 |
| **Nama Mahasiswa & NIM** | 1. Fauzan Wisam Falahul Bashiroh (NIM: 264311041)<br>2. Nazhwa Al Karana Putri (NIM: 264311051)<br>3. Panji Yuwono W (NIM: 264311054) |
| **Objek & proses bisnis organisasi** | Sistem Informasi Manajemen Bisnis Terpadu untuk Pelaku UMKM (**BizNusa Optima**) — Mengelola data pemilik usaha (`owner_umkm`), staf kasir (`staf_umkm`), absensi karyawan, aduan pelanggan, stok gudang, transaksi penjualan, serta status pembayaran secara terintegrasi. |
| **DBMS sumber** | MySQL / MariaDB (`db_biznusa`) |
| **DBMS tujuan migrasi** | MongoDB — Document Database (Database: `db_biznusa`, Koleksi: `transaksi`) |
| **Tautan repositori Git** | https://github.com/alkaranaaa28-source/Project-Biznusa-Optima-Kelompok8 |

---

## Pemetaan Proses Bisnis ke Struktur Database

| No. | Proses Bisnis Utama | Tabel di MySQL (Jika Tetap) | Struktur / Koleksi di DBMS Tujuan (MongoDB) |
| :-: | :--- | :--- | :--- |
| 1 | **Manajemen Data Master Pemilik Usaha, Staf & Operasional Internal**<br>(Pengelolaan data `owner_umkm`, `staf_umkm`, kehadiran harian, penanganan komplain, dan ketersediaan barang gudang). | `owner_umkm`, `staf_umkm`, `absensi`, `aduan_pelanggan`, `stok_gudang` (tetap dipertahankan di MySQL InnoDB untuk menjamin integritas referensial PK-FK dan transaksi ACID). | Atribut identitas ringkas staf (`id_staf`, `nama_staf`) dan pemilik usaha (`id_owner`, `nama_owner`) disematkan (*embedded*) sebagai sub-dokumen `staf.owner` di dalam koleksi `transaksi`. |
| 2 | **Pencatatan Transaksi Penjualan & Status Pembayaran**<br>(Perekaman nominal transaksi kasir serta pelacakan status `'Belum Lunas'` / `'Lunas'`). | `transaksi` (`id_transaksi`, `total_transaksi`, `id_staf`) dan `pembayaran` (`id_pembayaran`, `status_pembayaran`, `id_transaksi`) | Koleksi `transaksi` — Dokumen BSON terpadu yang menyatukan `id_transaksi`, `total_transaksi`, objek `staf` (beserta objek `owner`), dan objek `pembayaran` (`id_pembayaran`, `status_pembayaran`) dalam satu dokumen utuh. |
| 3 | **Pencarian Riwayat Transaksi & Rekapitulasi Laporan Omzet**<br>(Penelusuran transaksi per staf kasir dan status pelunasan untuk dashboard pemilik usaha). | Operasi `JOIN` 3 tabel (`transaksi`, `pembayaran`, `staf_umkm`) dengan filter `WHERE` | Kueri pembacaan tunggal (`db.transaksi.findOne` / `find`) dan *Aggregation Pipeline* tanpa `JOIN`, dipercepat dengan *Compound Index* pada `(staf.id_staf, pembayaran.status_pembayaran)`. |

---

## Bukti Unjuk Kerja CRUD pada DBMS Tujuan (MongoDB)

| Operasi | Perintah yang Dijalankan | Hasil / Kondisi Data Setelah Eksekusi |
| :--- | :--- | :--- |
| **INSERT (Create)** | `db.transaksi.insertOne({ _id: "TR004", id_transaksi: "TR004", total_transaksi: 200000, staf: { id_staf: "ST001", nama_staf: "Andi Pratama", owner: { id_owner: "OW001", nama_owner: "Bu Yuyun Winarti" } }, pembayaran: { id_pembayaran: "PB004", status_pembayaran: "Belum Lunas" } });` | Server mengembalikan `{ acknowledged: true, insertedId: 'TR004' }`. Dokumen transaksi terpadu `TR004` berhasil disimpan secara fisik ke koleksi `transaksi` dengan seluruh sub-dokumen `staf`, `owner`, dan `pembayaran` tersemat utuh. |
| **SELECT (Read)** | `db.transaksi.findOne({ _id: "TR004" });` | Server langsung mengembalikan objek dokumen JSON lengkap untuk `_id: 'TR004'` (`total_transaksi: 200000`, `staf: Andi Pratama`, `owner: Bu Yuyun Winarti`, `pembayaran: PB004 / Belum Lunas`) dalam satu kali pembacaan tanpa `JOIN` 3 tabel. |
| **UPDATE** | `db.transaksi.updateOne({ _id: "TR004" }, { $set: { "pembayaran.status_pembayaran": "Lunas" } });` | Server merespons `{ acknowledged: true, insertedId: null, matchedCount: 1, modifiedCount: 1, upsertedCount: 0 }`. Ditemukan 1 dokumen yang cocok dan 1 dokumen berhasil diperbarui status pembayarannya menjadi `'Lunas'`. |
| **DELETE** | `db.transaksi.deleteOne({ _id: "TR004" });` | Server merespons `{ acknowledged: true, deletedCount: 1 }`. Tepat 1 dokumen uji (`_id: 'TR004'`) berhasil dihapus secara permanen dari koleksi `transaksi`. |

---

## Skrip Lengkap untuk Repositori (`target-db/`)

Simpan skrip MongoDB berikut ke dalam folder `target-db/` pada repositori Git kelompok BizNusa Optima agar siap dijalankan kapan saja saat pemeriksaan maupun demonstrasi akhir:

### 1. CREATE (`insertOne`)
```javascript
db.transaksi.insertOne({
    _id: "TR004",
    id_transaksi: "TR004",
    total_transaksi: 200000,
    staf: {
        id_staf: "ST001",
        nama_staf: "Andi Pratama",
        owner: {
            id_owner: "OW001",
            nama_owner: "Bu Yuyun Winarti"
        }
    },
    pembayaran: {
        id_pembayaran: "PB004",
        status_pembayaran: "Belum Lunas"
    }
});
```
**Output Mongosh:**
```javascript
{
  acknowledged: true,
  insertedId: 'TR004'
}
```

### 2. READ (`findOne`)
```javascript
db.transaksi.findOne({
    _id: "TR004"
});
```
**Output Mongosh:**
```javascript
{
  _id: 'TR004',
  id_transaksi: 'TR004',
  total_transaksi: 200000,
  staf: {
    id_staf: 'ST001',
    nama_staf: 'Andi Pratama',
    owner: {
      id_owner: 'OW001',
      nama_owner: 'Bu Yuyun Winarti'
    }
  },
  pembayaran: {
    id_pembayaran: 'PB004',
    status_pembayaran: 'Belum Lunas'
  }
}
```

### 3. UPDATE (`updateOne`)
```javascript
db.transaksi.updateOne(
    { _id: "TR004" },
    {
        $set: {
            "pembayaran.status_pembayaran": "Lunas"
        }
    }
);
```
**Output Mongosh:**
```javascript
{
  acknowledged: true,
  insertedId: null,
  matchedCount: 1,
  modifiedCount: 1,
  upsertedCount: 0
}
```

### 4. DELETE (`deleteOne`)
```javascript
db.transaksi.deleteOne({
    _id: "TR004"
});
```
**Output Mongosh:**
```javascript
{
  acknowledged: true,
  deletedCount: 1
}
```

---

## POST-TEST

### 1. Jelaskan keterkaitan antara proses bisnis organisasi yang Anda pilih dengan struktur database yang dibuat!
Proses bisnis utama pada **BizNusa Optima** berfokus pada pengelolaan operasional harian pelaku UMKM—mulai dari pendataan pemilik usaha (`owner_umkm`), staf kasir (`staf_umkm`), pencatatan kehadiran (`absensi`), penanganan keluhan (`aduan_pelanggan`), manajemen persediaan barang (`stok_gudang`), hingga pencatatan penjualan kasir (`transaksi`) dan pelunasannya (`pembayaran`).

Keterkaitan alur proses bisnis tersebut menentukan dua struktur penyimpanan yang saling melengkapi (*Polyglot Persistence*):
* **Struktur Relasional (3NF) di MySQL (`db_biznusa`):** Aktivitas operasional yang membutuhkan ketelitian hitung stok, validasi relasi antar-staf, dan konsistensi transaksi kasir harian disimpan ke dalam 7 tabel ternormalisasi dengan kunci relasi (`PK–FK`) agar tidak terjadi anomali perubahan data maupun duplikasi data master.
* **Struktur Dokumen Terpadu (*Embedded Document*) di MongoDB (`db_biznusa`, koleksi `transaksi`):** Pada proses bisnis pelaporan dan pemantauan riwayat transaksi oleh pemilik usaha, informasi transaksi selalu dibaca bersamaan dengan staf kasir yang melayani, pemilik usahanya, dan status pembayarannya. Oleh karena itu, entitas `transaksi`, `staf` (beserta sub-dokumen `owner`), dan `pembayaran` disatukan ke dalam satu dokumen BSON utuh agar riwayat transaksi dan rekapitulasi omzet dapat ditampilkan dalam satu kali akses tanpa beban `JOIN` 3 tabel.

### 2. Apa perbedaan cara menjalankan SELECT, INSERT, UPDATE, dan DELETE antara MySQL dan DBMS tujuan kelompok Anda?
Perbedaan mendasarnya terletak pada paradigma bahasa kueri—MySQL menggunakan sintaks deklaratif berbasis tabel (SQL), sedangkan MongoDB menggunakan pemanggilan *method* JavaScript/JSON berbasis dokumen BSON pada koleksi (`db.transaksi.<method>()`):

| Operasi | MySQL (SQL Relasional — `db_biznusa`) | MongoDB (Document Database — `db_biznusa`) | Perbedaan Teknis Utama |
| :--- | :--- | :--- | :--- |
| **SELECT (Read)** | `SELECT * FROM transaksi t JOIN pembayaran p ON t.id_transaksi = p.id_transaksi WHERE t.id_transaksi = 'TR004';` | `db.transaksi.findOne({ _id: "TR004" });` | MySQL memerlukan klausa `JOIN` untuk menyatukan data dari tabel terpisah, sedangkan MongoDB cukup memanggil `findOne()` dengan objek filter JSON karena seluruh data terkait sudah tertanam di dalam satu dokumen. |
| **INSERT (Create)** | `INSERT INTO transaksi VALUES ('TR004', 200000, 'ST001');` *(diikuti `INSERT` terpisah ke tabel `pembayaran`)* | `db.transaksi.insertOne({ _id: "TR004", id_transaksi: "TR004", total_transaksi: 200000, staf: { id_staf: "ST001", nama_staf: "Andi Pratama", owner: { id_owner: "OW001", nama_owner: "Bu Yuyun Winarti" } }, pembayaran: { id_pembayaran: "PB004", status_pembayaran: "Belum Lunas" } });` | MySQL memasukkan baris data ke masing-masing tabel secara terpisah mengikuti urutan *Foreign Key*, sedangkan MongoDB menyisipkan satu objek dokumen bersarang lengkap sekaligus melalui `insertOne()`. |
| **UPDATE (Update)** | `UPDATE pembayaran SET status_pembayaran = 'Lunas' WHERE id_transaksi = 'TR004';` | `db.transaksi.updateOne({ _id: "TR004" }, { $set: { "pembayaran.status_pembayaran": "Lunas" } });` | MySQL memperbarui kolom spesifik pada tabel `pembayaran` menggunakan klausa `SET`, sedangkan MongoDB menggunakan operator atomik `$set` dengan notasi titik (*dot notation*) untuk mengubah atribut di dalam sub-dokumen tanpa menimpa *field* lainnya. |
| **DELETE (Delete)** | `DELETE FROM pembayaran WHERE id_transaksi = 'TR004'; DELETE FROM transaksi WHERE id_transaksi = 'TR004';` | `db.transaksi.deleteOne({ _id: "TR004" });` | Di MySQL, penghapusan harus memperhatikan urutan ketergantungan *Foreign Key* (menghapus anak di `pembayaran` sebelum induk di `transaksi`), sedangkan di MongoDB cukup satu perintah `deleteOne()` untuk menghapus seluruh dokumen beserta sub-dokumen di dalamnya. |

### 3. Kendala apa yang muncul saat mengimplementasikan rancangan ke DBMS tujuan dan bagaimana kelompok menyelesaikannya?
1. **Ketiadaan Foreign Key Constraint Bawaan & Risiko Duplikasi ID Bisnis:** MongoDB bersifat *schema-flexible* sehingga secara bawaan hanya mengunci keunikan *field* `_id`. Kelompok menyelesaikannya dengan menetapkan kode transaksi (`'TR004'`) secara eksplisit sebagai `_id` dokumen serta membuat *Unique Index* pada atribut `pembayaran.id_pembayaran` untuk mencegah duplikasi nomor pembayaran.
2. **Pemindaian Penuh Koleksi (`COLLSCAN`) pada Pencarian Terfilter:** Inspeksi `.explain('executionStats')` pada pencarian riwayat transaksi per staf dan status bayar awalnya menunjukkan `COLLSCAN`. Kelompok menyelesaikannya dengan membuat *Compound Index* pada `(staf.id_staf, pembayaran.status_pembayaran)` dan menerapkan *projection* sehingga metode akses berubah menjadi `IXSCAN` (< 1 ms) sekaligus menghemat *payload* jaringan.
3. **Potensi Ketidaksinkronan Data Master Akibat Denormalisasi (*Embedding*):** Menyematkan `nama_staf` (`Andi Pratama`) dan `nama_owner` (`Bu Yuyun Winarti`) di dalam setiap dokumen transaksi menimbulkan redundansi jika suatu saat terjadi perubahan nama staf di MySQL. Kelompok membatasi hanya atribut ringkas yang stabil saja yang di-*embed* ke MongoDB serta merancang aturan sinkronisasi pembaruan massal (`updateMany`) dari sisi aplikasi apabila terjadi perubahan pada data master di MySQL.
4. **Pengaturan Batasan Hak Akses (*Least Privilege*) Antar-Peran Pengguna:** Koneksi awal menggunakan akun admin membuka risiko penghapusan dokumen transaksi secara tidak sengaja oleh pengguna pelaporan. Kelompok menerapkan mekanisme RBAC MongoDB dengan memisahkan akun pelaporan/auditor yang hanya diberi peran `read` (*read-only*, sehingga perintah `deleteOne` otomatis ditolak dengan error *not authorized*) dan akun layanan sinkronisasi POS yang diberi peran `readWrite`.

---

## C. Struktur Repositori Git Kelompok BizNusa Optima

Tautan repositori: https://github.com/alkaranaaa28-source/Project-Biznusa-Optima-Kelompok8