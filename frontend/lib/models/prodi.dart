class Prodi {
  int? id;
  String prodi;
  String kode;

  Prodi({
    this.id,
    required this.prodi,
    required this.kode,
  });

  factory Prodi.fromJson(Map<String, dynamic> json) => Prodi(
    id: json['id'],
    prodi: json['prodi'],
    kode: json['kode'],
  );

  Map<String, dynamic> toJson() => {
    'prodi': prodi,
    'kode': kode,
  };
}