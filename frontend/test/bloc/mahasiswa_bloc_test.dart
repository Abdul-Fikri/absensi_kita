import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';

void main() {
  group('MahasiswaBloc', () {
    late HttpServer server;
    late List<Map<String, dynamic>> permintaan;
    late MahasiswaBloc bloc;

    setUpAll(() async {
      server = await HttpServer.bind('127.0.0.1', 8000);
      server.listen((request) async {
        final isi = await utf8.decoder.bind(request).join();
        permintaan.add({
          'metode': request.method,
          'jalur': request.uri.path,
          'parameter': request.uri.queryParameters,
          'isi': isi,
        });

        final mahasiswa = {
          'id': 7,
          'nim': '2024001',
          'nama': 'Alya Putri',
          'program_studi': 'Informatika',
          'angkatan': 2024,
        };

        if (request.method == 'DELETE') {
          request.response.statusCode = HttpStatus.noContent;
        } else {
          request.response.headers.contentType = ContentType.json;
          if (request.method == 'GET' && request.uri.path == '/api/mahasiswa') {
            request.response.write(
              jsonEncode({
                'pesan': 'Daftar mahasiswa berhasil ditemukan.',
                'data': [mahasiswa],
                'halaman': {
                  'halaman_saat_ini': 2,
                  'jumlah_halaman': 3,
                  'data_per_halaman': 10,
                  'jumlah_data': 21,
                },
              }),
            );
          } else if (request.method == 'POST') {
            request.response.statusCode = HttpStatus.created;
            request.response.write(
              jsonEncode({
                'pesan': 'Data mahasiswa berhasil dibuat.',
                'data': mahasiswa,
              }),
            );
          } else if (request.method == 'PUT') {
            request.response.write(
              jsonEncode({
                'pesan': 'Data mahasiswa berhasil diperbarui.',
                'data': mahasiswa,
              }),
            );
          } else {
            request.response.write(
              jsonEncode({
                'pesan': 'Data mahasiswa berhasil ditemukan.',
                'data': mahasiswa,
              }),
            );
          }
        }

        await request.response.close();
      });
    });

    setUp(() {
      permintaan = [];
      bloc = MahasiswaBloc();
    });

    tearDown(() async {
      await bloc.close();
    });

    tearDownAll(() async {
      await server.close(force: true);
    });

    test('menangani operasi daftar, detail, tambah, ubah, dan hapus', () async {
      final tungguDaftar = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateLoadedList,
      );
      bloc.add(MahasiswaEventLoadList('Alya', 2));
      final daftar = await tungguDaftar as MahasiswaStateLoadedList;

      expect(daftar.mahasiswa, hasLength(1));
      expect(daftar.mahasiswa.single.nama, 'Alya Putri');
      expect(daftar.halamanSaatIni, 2);
      expect(daftar.jumlahHalaman, 3);
      expect(permintaan.first['parameter']['cari'], 'Alya');
      expect(permintaan.first['parameter']['halaman'], '2');

      final tungguDetail = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateLoaded,
      );
      bloc.add(MahasiswaEventLoad('7'));
      final detail = await tungguDetail as MahasiswaStateLoaded;
      expect(detail.mahasiswa.id, 7);
      expect(permintaan[1]['jalur'], '/api/mahasiswa/7');

      final mahasiswa = Mahasiswa(
        id: 7,
        nim: '2024001',
        nama: 'Alya Putri',
        programStudi: 'Informatika',
        angkatan: 2024,
      );

      final tungguSimpan = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateSaved,
      );
      bloc.add(
        MahasiswaEventSave(
          Mahasiswa(
            nim: mahasiswa.nim,
            nama: mahasiswa.nama,
            programStudi: mahasiswa.programStudi,
            angkatan: mahasiswa.angkatan,
          ),
        ),
      );
      final tersimpan = await tungguSimpan as MahasiswaStateSaved;
      expect(tersimpan.message, 'Data mahasiswa berhasil dibuat.');
      expect(permintaan[2]['metode'], 'POST');
      expect(permintaan[2]['jalur'], '/api/mahasiswa');
      expect(jsonDecode(permintaan[2]['isi'])['program_studi'], 'Informatika');

      final tungguUbah = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateUpdated,
      );
      bloc.add(MahasiswaEventUpdate(mahasiswa));
      final diubah = await tungguUbah as MahasiswaStateUpdated;
      expect(diubah.mahasiswa.id, 7);
      expect(permintaan[3]['metode'], 'PUT');
      expect(permintaan[3]['jalur'], '/api/mahasiswa/7');

      final tungguHapus = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateDeleted,
      );
      bloc.add(MahasiswaEventDelete('7'));
      final terhapus = await tungguHapus as MahasiswaStateDeleted;
      expect(terhapus.message, 'Data mahasiswa berhasil dihapus.');
      expect(permintaan[4]['metode'], 'DELETE');
      expect(permintaan[4]['jalur'], '/api/mahasiswa/7');
    });
  });
}
