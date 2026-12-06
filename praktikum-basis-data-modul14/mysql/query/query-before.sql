USE db_biznusa;

EXPLAIN
SELECT *
FROM transaksi t
JOIN pembayaran p ON t.id_transaksi = p.id_transaksi
JOIN staf_umkm s ON t.id_staf = s.id_staf
WHERE p.status_pembayaran = 'Lunas'
GROUP BY s.id_staf, s.nama_staf
ORDER BY SUM(t.total_transaksi) DESC;