class Mahasiswa {
  const Mahasiswa({
    this.id,
    required this.nim,
    required this.nama,
    required this.programStudi,
    required this.angkatan,
  });

  final int? id;
  final String nim;
  final String nama;
  final String programStudi;
  final int angkatan;

  factory Mahasiswa.fromJson(Map<String, dynamic> json) {
    final id = _bilangan(json['id'], 'id');
    final angkatan = _bilangan(json['angkatan'], 'angkatan');

    return Mahasiswa(
      id: id,
      nim: _teks(json['nim'], 'nim'),
      nama: _teks(json['nama'], 'nama'),
      programStudi: _teks(json['program_studi'], 'program_studi'),
      angkatan: angkatan,
    );
  }

  Map<String, dynamic> toJson() => {
    'nim': nim,
    'nama': nama,
    'program_studi': programStudi,
    'angkatan': angkatan,
  };

  static int _bilangan(Object? nilai, String namaField) {
    if (nilai is int) {
      return nilai;
    }

    if (nilai is String) {
      final hasil = int.tryParse(nilai);
      if (hasil != null) {
        return hasil;
      }
    }

    throw FormatException('Nilai $namaField dari API tidak valid.');
  }

  static String _teks(Object? nilai, String namaField) {
    if (nilai is String) {
      return nilai;
    }

    throw FormatException('Nilai $namaField dari API tidak valid.');
  }
}
