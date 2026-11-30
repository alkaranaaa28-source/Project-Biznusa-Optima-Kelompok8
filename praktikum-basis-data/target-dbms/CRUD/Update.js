db.transaksi.updateOne(
  { id_transaksi: "TR005" },
  { $set: { "pembayaran.status_pembayaran": "Lunas" } }
);
