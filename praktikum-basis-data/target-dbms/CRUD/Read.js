db.transaksi.find(
  { "staf.id_staf": "ST001" },
  { _id: 0, id_transaksi: 1, total_transaksi: 1, "pembayaran.status_pembayaran": 1 }
);
