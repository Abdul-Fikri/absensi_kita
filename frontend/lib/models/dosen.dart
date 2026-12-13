class Dosen {
  int? id;
  String? nidn;
  String nama;

  Dosen({this.id, this.nidn, required this.nama});

  factory Dosen.fromJson(Map<String, dynamic> json) =>
      Dosen(id: json['id'], nidn: json['nidn'], nama: json['nama']);

  Map<String, dynamic> toJson() => {'nidn': nidn, 'nama': nama};
}
