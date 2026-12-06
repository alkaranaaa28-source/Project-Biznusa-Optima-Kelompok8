USE db_biznusa;

-- 1. Transaksi berhasil (UPDATE + COMMIT)
SELECT * FROM pembayaran WHERE id_pembayaran = 'PB002';
START TRANSACTION;
UPDATE pembayaran
SET status_pembayaran = 'Lunas'
WHERE id_pembayaran = 'PB002';
COMMIT;
SELECT * FROM pembayaran WHERE id_pembayaran = 'PB002';

-- 2. Transaksi dibatalkan (UPDATE + ROLLBACK)
SELECT * FROM transaksi WHERE id_transaksi = 'TR001';
START TRANSACTION;
UPDATE transaksi
SET total_transaksi = 9999999
WHERE id_transaksi = 'TR001';
SELECT * FROM transaksi WHERE id_transaksi = 'TR001';
ROLLBACK;
SELECT * FROM transaksi WHERE id_transaksi = 'TR001';

-- 3. Beberapa operasi dalam satu transaksi + COMMIT
SELECT * FROM stok_gudang WHERE id_stok = 'SK001';
START TRANSACTION;
INSERT INTO transaksi (id_transaksi, tanggal_transaksi, total_transaksi, id_staf)
VALUES ('TR006', '2026-12-02 10:00:00', 150000, 'ST001');
INSERT INTO pembayaran (id_pembayaran, id_transaksi, status_pembayaran)
VALUES ('PB006', 'TR006', 'Lunas');
UPDATE stok_gudang
SET jumlah_stok = jumlah_stok - 3
WHERE id_stok = 'SK001';
COMMIT;
SELECT * FROM transaksi WHERE id_transaksi = 'TR006';
SELECT * FROM pembayaran WHERE id_pembayaran = 'PB006';
SELECT * FROM stok_gudang WHERE id_stok = 'SK001';
