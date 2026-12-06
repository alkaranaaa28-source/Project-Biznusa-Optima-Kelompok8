CREATE INDEX idx_pembayaran_status ON pembayaran (status_pembayaran);

EXPLAIN
SELECT
    s.id_staf,
    s.nama_staf,
    COUNT(t.id_transaksi) AS jumlah_transaksi,
    SUM(t.total_transaksi) AS total_omzet
FROM transaksi t
JOIN pembayaran p ON t.id_transaksi = p.id_transaksi
JOIN staf_umkm s ON t.id_staf = s.id_staf
WHERE p.status_pembayaran = 'Lunas'
GROUP BY s.id_staf, s.nama_staf
ORDER BY total_omzet DESC;