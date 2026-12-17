import 'package:frontend/models/prodi.dart';

class Mahasiswa {
  int? id;
  String nim;
  String nama;
  int? prodiId;
  Prodi? prodi;
  int angkatan;

  Mahasiswa({
    this.id,
    required this.nim,
    required this.nama,
    this.prodiId,
    this.prodi,
    required this.angkatan,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
    id: json['id'],
    nim: json['nim'],
    nama: json['nama'],
    prodiId: json['prodi_id'] != null ? int.tryParse(json['prodi_id'].toString())
        : null ,
    prodi: json['prodi'] != null
        ? Prodi.fromJson(json['prodi'] as Map<String, dynamic>)
        : null,
    angkatan: int.parse(json['angkatan'].toString()),
  );

  Map<String, dynamic> toJson() => {
    'nim': nim,
    'nama': nama,
    'prodi_id': prodi?.id ?? prodiId,
    'angkatan': angkatan,
  };
}
