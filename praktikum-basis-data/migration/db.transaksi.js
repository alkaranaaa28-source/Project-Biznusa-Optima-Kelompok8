
db.sql_dump.deleteOne({
  type: "table",
  name: "transaksi"
});

db.sql_dump.insertOne({
  type: "table",
  name: "transaksi",
  data: [
    {
      id_transaksi: "TR001",
      total_transaksi: 150000,
      id_staf: "ST001"
    },
    {
      id_transaksi: "TR002",
      total_transaksi: 250000,
      id_staf: "ST002"
    },
    {
      id_transaksi: "TR003",
      total_transaksi: 175000,
      id_staf: "ST003"
    }
  ]
});

db.sql_dump.aggregate([
  {
    $match: {
      type: "table",
      name: "transaksi"
    }
  },
  {
    $unwind: "$data"
  },
  {
    $replaceRoot: {
      newRoot: "$data"
    }
  },
  {
    $set: {
      _id: "$id_transaksi"
    }
  },
  {
    $unset: "id_transaksi"
  },
  {
    $out: "transaksi_baru"
  }
]);
