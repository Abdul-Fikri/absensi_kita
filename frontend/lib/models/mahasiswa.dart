class Mahasiswa {
  int? id;
  String nim;
  String nama;
  String programStudi;
  int angkatan;

  Mahasiswa({
    this.id,
    required this.nim,
    required this.nama,
    required this.programStudi,
    required this.angkatan,
  });

  factory Mahasiswa.fromJson(Map<String, dynamic> json) => Mahasiswa(
    id: json['id'],
    nim: json['nim'],
    nama: json['nama'],
    programStudi: json['program_studi'],
    angkatan: int.parse(json['angkatan'].toString()),
  );

  Map<String, dynamic> toJson() => {
    'nim': nim,
    'nama': nama,
    'program_studi': programStudi,
    'angkatan': angkatan,
  };
}
