class JadwalMatakuliah {
  String id;
  String kodeMatkul;
  String namaMatkul;
  String? dosen;
  String? hari;
  int? jamMulai;
  int? jamSelesai;

  JadwalMatakuliah({
    required this.id,
    required this.kodeMatkul,
    required this.namaMatkul,
    this.dosen,
    this.hari,
    this.jamMulai,
    this.jamSelesai,
  });

  factory JadwalMatakuliah.fromJson(Map<String, dynamic> json) =>
      JadwalMatakuliah(
        id: json["id"],
        kodeMatkul: json["kode_matkul"],
        namaMatkul: json["nama_matkul"],
        dosen: json["dosen"] ?? "",
        hari: json["hari"] ?? "",
        jamMulai: json["jam_mulai"] ?? 0 ,
        jamSelesai: json["jam_selesai"] ?? 0,
      );

  Map<String, dynamic> toJson() => {
    "kode_matkul": kodeMatkul,
    "nama_matkul": namaMatkul,
    "dosen": dosen,
    "hari": hari,
    "jam_mulai": jamMulai,
    "jam_selesai": jamSelesai,
  };
}
