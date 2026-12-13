import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/mahasiswa.dart';

void main() {
  test('mengonversi angkatan YEAR dari string menjadi integer', () {
    final mahasiswa = Mahasiswa.fromJson({
      'id': 1,
      'nim': '2024001',
      'nama': 'Alya Putri',
      'program_studi': 'Informatika',
      'angkatan': '2024',
    });

    expect(mahasiswa.angkatan, 2024);
    expect(mahasiswa.toJson()['angkatan'], 2024);
  });
}
