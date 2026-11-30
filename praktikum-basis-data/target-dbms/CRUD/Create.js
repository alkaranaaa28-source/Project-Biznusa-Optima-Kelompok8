db.transaksi.insertOne({
  id_transaksi: "TR006",
  tanggal_transaksi: "2026-11-24 08:30:00",
  total_transaksi: 120000,
  staf: { id_staf: "ST002", nama_staf: "Siti Aminah" },
  pembayaran: { id_pembayaran: "PB006", metode_bayar: "QRIS", status_pembayaran: "Lunas" }
});
