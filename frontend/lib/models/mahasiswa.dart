import 'package:frontend/models/prodi.dart';

class Mahasiswa {
  int? id;
  String nim;
  String nama;
  Prodi prodi;
  int angkatan;

  Mahasiswa({
    this.id,
    required this.nim,
    required this.nama,
    required this.prodi,
    required this.angkatan,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
    id: json['id'],
    nim: json['nim'],
    nama: json['nama'],
    prodi: Prodi.fromJson(json['prodi']),
    angkatan: int.parse(json['angkatan'].toString()),
  );

  Map<String, dynamic> toJson() => {
    'nim': nim,
    'nama': nama,
    'prodi_id': prodi.id,
    'angkatan': angkatan,
  };
}
