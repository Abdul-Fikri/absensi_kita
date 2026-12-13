import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/mahasiswa.dart';

void main() {
  group('CRUD BLoC', () {
    late HttpServer server;
    late List<Map<String, dynamic>> permintaan;
    late DosenBloc dosenBloc;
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
        final dosen = {'id': 12, 'nidn': '0012345678', 'nama': 'Contoh Dosen'};

        if (request.method == 'DELETE' &&
            (request.uri.path == '/api/dosen/99' ||
                request.uri.path == '/api/dosen/98')) {
          request.response.statusCode = HttpStatus.conflict;
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode(
              request.uri.path == '/api/dosen/99'
                  ? {'pesan': 'Dosen masih digunakan oleh absensi.'}
                  : {'kesalahan': 'Konflik penghapusan.'},
            ),
          );
        } else if (request.method == 'DELETE') {
          request.response.statusCode = HttpStatus.noContent;
        } else {
          request.response.headers.contentType = ContentType.json;
          if (request.method == 'GET' && request.uri.path == '/api/dosen') {
            request.response.write(
              jsonEncode({
                'pesan': 'Daftar dosen berhasil ditemukan.',
                'data': [dosen],
                'halaman': {
                  'halaman_saat_ini': 1,
                  'jumlah_halaman': 2,
                  'data_per_halaman': 10,
                  'jumlah_data': 11,
                },
              }),
            );
          } else if (request.method == 'GET' &&
              request.uri.path == '/api/mahasiswa') {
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
          } else if (request.method == 'POST' &&
              request.uri.path == '/api/dosen') {
            request.response.statusCode = HttpStatus.created;
            request.response.write(
              jsonEncode({
                'pesan': 'Data dosen berhasil dibuat.',
                'data': dosen,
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
          } else if (request.method == 'PUT' &&
              request.uri.path.startsWith('/api/dosen/')) {
            request.response.write(
              jsonEncode({
                'pesan': 'Data dosen berhasil diperbarui.',
                'data': dosen,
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
                'data': request.uri.path.startsWith('/api/dosen/')
                    ? dosen
                    : mahasiswa,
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
      dosenBloc = DosenBloc();
    });

    tearDown(() async {
      await bloc.close();
      await dosenBloc.close();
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

    test('menangani operasi CRUD dosen', () async {
      final tungguDaftar = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateLoadedList,
      );
      dosenBloc.add(DosenEventLoadList('Contoh', 1));
      final daftar = await tungguDaftar as DosenStateLoadedList;

      expect(daftar.dosen, hasLength(1));
      expect(daftar.dosen.single.nama, 'Contoh Dosen');
      expect(daftar.dosen.single.nidn, '0012345678');
      expect(daftar.halamanSaatIni, 1);
      expect(daftar.jumlahHalaman, 2);
      expect(permintaan.first['jalur'], '/api/dosen');
      expect(permintaan.first['parameter']['cari'], 'Contoh');

      final tungguDetail = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateLoaded,
      );
      dosenBloc.add(DosenEventLoad('12'));
      final detail = await tungguDetail as DosenStateLoaded;
      expect(detail.dosen.id, 12);
      expect(permintaan[1]['jalur'], '/api/dosen/12');

      final tungguSimpan = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateSaved,
      );
      dosenBloc.add(DosenEventSave(Dosen(nama: 'Contoh Dosen')));
      final tersimpan = await tungguSimpan as DosenStateSaved;
      expect(tersimpan.message, 'Data dosen berhasil dibuat.');
      expect(permintaan[2]['metode'], 'POST');
      expect(jsonDecode(permintaan[2]['isi'])['nidn'], isNull);
      expect(jsonDecode(permintaan[2]['isi'])['nama'], 'Contoh Dosen');

      final tungguUbah = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateUpdated,
      );
      dosenBloc.add(
        DosenEventUpdate(
          Dosen(id: 12, nidn: '0012345678', nama: 'Dosen Diperbarui'),
        ),
      );
      final diubah = await tungguUbah as DosenStateUpdated;
      expect(diubah.dosen.id, 12);
      expect(permintaan[3]['metode'], 'PUT');
      expect(permintaan[3]['jalur'], '/api/dosen/12');
      expect(jsonDecode(permintaan[3]['isi'])['nama'], 'Dosen Diperbarui');

      final tungguHapus = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateDeleted,
      );
      dosenBloc.add(DosenEventDelete('12'));
      final terhapus = await tungguHapus as DosenStateDeleted;
      expect(terhapus.message, 'Data dosen berhasil dihapus.');
      expect(permintaan[4]['metode'], 'DELETE');
      expect(permintaan[4]['jalur'], '/api/dosen/12');

      final tungguKonflik = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateError,
      );
      dosenBloc.add(DosenEventDelete('99'));
      final konflik = await tungguKonflik as DosenStateError;
      expect(konflik.message, 'Dosen masih digunakan oleh absensi.');

      final tungguFallback = dosenBloc.stream.firstWhere(
        (state) => state is DosenStateError,
      );
      dosenBloc.add(DosenEventDelete('98'));
      final fallback = await tungguFallback as DosenStateError;
      expect(fallback.message, contains('409'));
    });
  });
}
