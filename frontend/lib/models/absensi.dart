import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/models/mata_kuliah.dart';

class Absensi {
  int? id;
  int mahasiswaId;
  int dosenId;
  int mataKuliahId;
  String tanggal;
  int pertemuan;
  String status;
  String? keterangan;
  Mahasiswa? mahasiswa;
  Dosen? dosen;
  MataKuliah? mataKuliah;

  Absensi({
    this.id,
    required this.mahasiswaId,
    required this.dosenId,
    required this.mataKuliahId,
    required this.tanggal,
    required this.pertemuan,
    required this.status,
    this.keterangan,
    this.mahasiswa,
    this.dosen,
    this.mataKuliah,
  });

  factory Absensi.fromJson(Map<String, dynamic> json) => Absensi(
    id: json['id'],
    mahasiswaId: json['mahasiswa_id'],
    dosenId: json['dosen_id'],
    mataKuliahId: json['mata_kuliah_id'],
    tanggal: json['tanggal'],
    pertemuan: json['pertemuan'],
    status: json['status'],
    keterangan: json['keterangan'],
    mahasiswa: json['mahasiswa'] == null
        ? null
        : Mahasiswa.fromJson(json['mahasiswa']),
    dosen: json['dosen'] == null ? null : Dosen.fromJson(json['dosen']),
    mataKuliah: json['mata_kuliah'] == null
        ? null
        : MataKuliah.fromJson(json['mata_kuliah']),
  );

  Map<String, dynamic> toJson() => {
    'mahasiswa_id': mahasiswaId,
    'dosen_id': dosenId,
    'mata_kuliah_id': mataKuliahId,
    'tanggal': tanggal,
    'pertemuan': pertemuan,
    'status': status,
    'keterangan': keterangan,
  };
}
