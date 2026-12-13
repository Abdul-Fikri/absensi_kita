class MataKuliah {
  int? id;
  String kodeMataKuliah;
  String namaMataKuliah;
  int sks;

  MataKuliah({
    this.id,
    required this.kodeMataKuliah,
    required this.namaMataKuliah,
    required this.sks,
  });

  factory MataKuliah.fromJson(Map<String, dynamic> json) => MataKuliah(
    id: json['id'],
    kodeMataKuliah: json['kode_mata_kuliah'],
    namaMataKuliah: json['nama_mata_kuliah'],
    sks: json['sks'],
  );

  Map<String, dynamic> toJson() => {
    'kode_mata_kuliah': kodeMataKuliah,
    'nama_mata_kuliah': namaMataKuliah,
    'sks': sks,
  };
}
