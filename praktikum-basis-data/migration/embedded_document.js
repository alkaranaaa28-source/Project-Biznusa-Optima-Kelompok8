// Embedded Document (Tabel transaksi dan staf_umkm)

db.transaksi.updateOne(
  { _id: "TR001" },
  {
    $set: {
      total_transaksi: 150000,
      staf_umkm: {
        id_staf: "ST001"
      }
    }
  },
  { upsert: true }
);

db.transaksi.updateOne(
  { _id: "TR002" },
  {
    $set: {
      total_transaksi: 250000,
      staf_umkm: {
        id_staf: "ST002"
      }
    }
  },
  { upsert: true }
);

db.transaksi.updateOne(
  { _id: "TR003" },
  {
    $set: {
      total_transaksi: 175000,
      staf_umkm: {
        id_staf: "ST003"
      }
    }
  },
  { upsert: true }
);
