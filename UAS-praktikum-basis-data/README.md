BAGIAN A — IDENTIFIKASI KEBUTUHAN & RANCANGAN STRUKTUR DATA 
1. Alur Proses Bisnis & Kebutuhan Data [CPMK091 — SCPMK0910807]
Proses bisnis transaksi penjualan pada UMKM BizNusa Optima berjalan secara berurutan melalui empat tahapan utama:

•	Tahap 1 — Persiapan Data Master Usaha & Staf Kasir: Pemilik usaha UMKM mendaftarkan profil usahanya ke dalam sistem (owner_umkm, yaitu Bu Yuyun Winarti dengan ID OW001), kemudian mendaftarkan akun staf kasir yang bertugas melayani transaksi harian (staf_umkm, yaitu Andi Pratama ST001, Siti Aminah ST002, dan Budi Santoso ST003).

•	Tahap 2 — Pencatatan Transaksi Penjualan Kasir: Ketika pelanggan melakukan pembelian produk, staf kasir yang bertugas menginput data transaksi penjualan baru ke dalam sistem (transaksi) dengan mencatat kode unik transaksi beserta total nominal belanjanya.

•	Tahap 3 — Pencatatan & Pembaruan Status Pembayaran: Setiap transaksi penjualan yang masuk otomatis terhubung dengan pencatatan pembayaran (pembayaran) yang memiliki status awal 'Belum Lunas', lalu diperbarui menjadi 'Lunas' setelah pelanggan menyelesaikan pembayaran.

•	Tahap 4 — Pemantauan Riwayat & Laporan Omzet: Pemilik usaha meninjau daftar riwayat transaksi per staf kasir serta memantau status pelunasan setiap transaksi sebagai dasar evaluasi penjualan harian.


Aktor (Pengguna) yang Terlibat:

•	Owner UMKM (OW001 — Bu Yuyun Winarti): Berperan sebagai pemilik usaha yang mengelola data staf kasir serta memantau laporan omzet dan status pelunasan transaksi.

•	Staf Kasir UMKM (ST001 — Andi Pratama, ST002 — Siti Aminah, ST003 — Budi Santoso): Berperan sebagai petugas operasional harian yang mencatat transaksi penjualan pelanggan dan memperbarui status pelunasan pembayaran.


Data yang Dicatat Selama Proses Berlangsung:

•	Data Owner (owner_umkm): id_owner dan nama_owner.

•	Data Staf Kasir (staf_umkm): id_staf, nama_staf, dan id_owner.

•	Data Transaksi Penjualan (transaksi): id_transaksi, total_transaksi, dan id_staf.

•	Data Pembayaran (pembayaran): id_pembayaran, status_pembayaran, dan id_transaksi.

Aturan Bisnis (Business Rules) yang Berlaku:

•	Aturan Kepemilikan Staf (One-to-Many): Satu pemilik usaha (owner_umkm) dapat membawahi banyak staf kasir, tetapi setiap staf kasir wajib terdaftar di bawah satu pemilik usaha yang sah melalui referensi kunci asing (id_owner).

•	Aturan Ketergantungan Transaksi dan Pembayaran (Referential Integrity): Catatan pembayaran (pembayaran) tidak dapat dibuat tanpa adanya kode transaksi induk (id_transaksi) yang sudah tercatat terlebih dahulu di tabel transaksi, dan nilai status_pembayaran dibatasi pada status yang valid ('Belum Lunas' atau 'Lunas').

•	Aturan Pertanggungjawaban Kasir: Setiap transaksi penjualan wajib memiliki nominal total_transaksi yang valid dan tercatat atas nama satu staf kasir yang bertugas (id_staf).


3. Penjelasan Struktur Tabel & Relasi
   
Tabel staf_umkm: Menyimpan master data staf kasir dengan kolom id_staf (VARCHAR(10)), nama_staf (VARCHAR(100) NOT NULL), dan id_owner (VARCHAR(10)). Kolom id_staf ditetapkan sebagai Primary Key (PK) karena format kode staf bersifat alfanumerik unik ('ST001', 'ST002', 'ST003'), sedangkan id_owner ditetapkan sebagai Foreign Key (FK) yang merujuk ke owner_umkm(id_owner) untuk menjamin keabsahan hubungan staf dengan pemilik usaha.

•	Tabel transaksi: Menyimpan catatan penjualan kasir dengan kolom id_transaksi (VARCHAR(10)), total_transaksi (DECIMAL(15,2) NOT NULL), dan id_staf (VARCHAR(10)). Kolom id_transaksi dipilih sebagai Primary Key (PK) bertipe VARCHAR(10) untuk menyimpan kode unik transaksi ('TR001', 'TR002', 'TR004'). Tipe data DECIMAL(15,2) pada total_transaksi dipilih agar perhitungan nominal mata uang Rupiah memiliki presisi desimal yang akurat tanpa risiko pembulatan. Kolom id_staf berfungsi sebagai Foreign Key (FK) yang merujuk ke staf_umkm(id_staf) guna melacak staf kasir yang melayani transaksi.

•	Tabel pembayaran: Menyimpan status pelunasan setiap transaksi dengan kolom id_pembayaran (VARCHAR(10)), status_pembayaran (VARCHAR(50) NOT NULL), dan id_transaksi (VARCHAR(10)). Kolom id_pembayaran ditetapkan sebagai Primary Key (PK) ('PB001', 'PB002', 'PB004'), status_pembayaran bertipe VARCHAR(50) untuk menyimpan keterangan pelunasan, dan id_transaksi ditetapkan sebagai Foreign Key (FK) yang merujuk ke transaksi(id_transaksi) agar tidak terjadi data pembayaran yatim (orphan record) tanpa transaksi induk.

5. Pemetaan Skema & Penyesuaian Rancangan
   
Saat rancangan dipetakan dari MySQL (relasional 3NF) ke MongoDB (Document Database — db_biznusa), dilakukan penyesuaian struktur dari tiga tabel terpisah menjadi satu koleksi dokumen terpadu (transaksi) menggunakan pola Embedded Document:

•	Pemetaan Kunci Utama (id_transaksi -> _id): Kolom id_transaksi yang sebelumnya menjadi Primary Key di MySQL dipetakan langsung menjadi atribut kunci utama dokumen _id di MongoDB (misalnya _id: 'TR004') sehingga pencarian transaksi berdasarkan ID langsung memanfaatkan indeks primer bawaan MongoDB.

•	Penyesuaian Relasi Staf dan Owner (Object Embedded): Atribut id_staf di MySQL yang sebelumnya memerlukan penggabungan (JOIN) ke tabel staf_umkm dan owner_umkm didenormalisasi menjadi sub-objek bersarang staf_umkm (memuat id_staf, nama_staf, serta objek owner_umkm berisi id_owner dan nama_owner) di dalam dokumen transaksi.

•	Penyesuaian Relasi Pembayaran (Embedded Object / Array): Tabel pembayaran yang sebelumnya terpisah di MySQL disematkan langsung ke dalam dokumen transaksi sebagai objek pembayaran (id_pembayaran dan status_pembayaran) maupun daftar array riwayat_pembayaran. Penyesuaian ini menghilangkan kebutuhan operasi JOIN 3 tabel saat aplikasi menampilkan riwayat transaksi dan status pelunasan kepada pemilik usaha.
