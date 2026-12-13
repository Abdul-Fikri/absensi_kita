import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/models/absensi.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/models/mata_kuliah.dart';

void main() {
  group('CRUD BLoC', () {
    late HttpServer server;
    late List<Map<String, dynamic>> permintaan;
    late DosenBloc dosenBloc;
    late MahasiswaBloc bloc;
    late MataKuliahBloc mataKuliahBloc;
    late AbsensiBloc absensiBloc;

    setUpAll(() async {
      server = await HttpServer.bind('127.0.0.1', 8000);
      server.listen((request) async {
        final isi = await utf8.decoder.bind(request).join();
        final isiData = isi.isEmpty
            ? <String, dynamic>{}
            : jsonDecode(isi) as Map<String, dynamic>;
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
        final mataKuliah = {
          'id': 22,
          'kode_mata_kuliah': 'IF101',
          'nama_mata_kuliah': 'Dasar Pemrograman',
          'sks': 3,
        };
        final absensi = {
          'id': 44,
          'mahasiswa_id': 7,
          'dosen_id': 12,
          'mata_kuliah_id': 22,
          'tanggal': '2026-09-01',
          'pertemuan': 1,
          'status': 'Hadir',
          'keterangan': null,
          'mahasiswa': mahasiswa,
          'dosen': dosen,
          'mata_kuliah': mataKuliah,
        };

        if (request.method == 'DELETE' &&
            request.uri.path == '/api/mata-kuliah/99') {
          request.response.statusCode = HttpStatus.conflict;
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({'pesan': 'Mata kuliah masih digunakan oleh absensi.'}),
          );
        } else if (request.method == 'DELETE' &&
            request.uri.path == '/api/mata-kuliah/98') {
          request.response.statusCode = HttpStatus.conflict;
          request.response.headers.contentType = ContentType.json;
          request.response.write(
            jsonEncode({'kesalahan': 'Konflik penghapusan.'}),
          );
        } else if (request.method == 'DELETE' &&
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
          if (request.method == 'GET' && request.uri.path == '/api/absensi') {
            request.response.write(
              jsonEncode({
                'pesan': 'Daftar absensi berhasil ditemukan.',
                'data': [absensi],
                'halaman': {
                  'halaman_saat_ini': 2,
                  'jumlah_halaman': 3,
                  'data_per_halaman': 10,
                  'jumlah_data': 21,
                },
              }),
            );
          } else if (request.method == 'GET' &&
              request.uri.path == '/api/mata-kuliah') {
            request.response.write(
              jsonEncode({
                'pesan': 'Daftar mata kuliah berhasil ditemukan.',
                'data': [mataKuliah],
                'halaman': {
                  'halaman_saat_ini': 2,
                  'jumlah_halaman':
                      request.uri.queryParameters['per_halaman'] == '100'
                      ? 1
                      : 4,
                  'data_per_halaman': 10,
                  'jumlah_data': 32,
                },
              }),
            );
          } else if (request.method == 'GET' &&
              request.uri.path == '/api/dosen') {
            request.response.write(
              jsonEncode({
                'pesan': 'Daftar dosen berhasil ditemukan.',
                'data': [dosen],
                'halaman': {
                  'halaman_saat_ini': 1,
                  'jumlah_halaman':
                      request.uri.queryParameters['per_halaman'] == '100'
                      ? 1
                      : 2,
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
                  'jumlah_halaman':
                      request.uri.queryParameters['per_halaman'] == '100'
                      ? 1
                      : 3,
                  'data_per_halaman': 10,
                  'jumlah_data': 21,
                },
              }),
            );
          } else if (request.method == 'POST' &&
              request.uri.path == '/api/absensi' &&
              isiData['mahasiswa_id'] == 98) {
            request.response.statusCode = HttpStatus.unprocessableEntity;
            request.response.write(
              jsonEncode({
                'pesan': 'Absensi mahasiswa untuk mata kuliah, tanggal, dan pertemuan ini sudah ada.',
              }),
            );
          } else if (request.method == 'POST' &&
              request.uri.path == '/api/absensi' &&
              isiData['mahasiswa_id'] == 99) {
            request.response.statusCode = HttpStatus.unprocessableEntity;
            request.response.write(
              jsonEncode({'kesalahan': 'Mahasiswa tidak ditemukan.'}),
            );
          } else if (request.method == 'POST' &&
              request.uri.path == '/api/absensi') {
            request.response.statusCode = HttpStatus.created;
            request.response.write(
              jsonEncode({
                'pesan': 'Data absensi berhasil dibuat.',
                'data': absensi,
              }),
            );
          } else if (request.method == 'POST' &&
              request.uri.path == '/api/mata-kuliah') {
            request.response.statusCode = HttpStatus.created;
            request.response.write(
              jsonEncode({
                'pesan': 'Data mata kuliah berhasil dibuat.',
                'data': mataKuliah,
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
              request.uri.path.startsWith('/api/absensi/')) {
            request.response.write(
              jsonEncode({
                'pesan': 'Data absensi berhasil diperbarui.',
                'data': absensi,
              }),
            );
          } else if (request.method == 'PUT' &&
              request.uri.path.startsWith('/api/mata-kuliah/')) {
            request.response.write(
              jsonEncode({
                'pesan': 'Data mata kuliah berhasil diperbarui.',
                'data': {
                  ...mataKuliah,
                  'nama_mata_kuliah': 'Dasar Pemrograman Lanjutan',
                },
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
                'data': request.uri.path.startsWith('/api/absensi/')
                    ? absensi
                    : request.uri.path.startsWith('/api/mata-kuliah/')
                    ? mataKuliah
                    : request.uri.path.startsWith('/api/dosen/')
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
      mataKuliahBloc = MataKuliahBloc();
      absensiBloc = AbsensiBloc();
    });

    tearDown(() async {
      await bloc.close();
      await dosenBloc.close();
      await mataKuliahBloc.close();
      await absensiBloc.close();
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
      expect(permintaan.first['parameter']['per_halaman'], '10');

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

    test('tidak mengirim pencarian mahasiswa kosong atau whitespace', () async {
      for (final cari in ['', '   ']) {
        final indeksPermintaan = permintaan.length;
        final tungguDaftar = bloc.stream.firstWhere(
          (state) => state is MahasiswaStateLoadedList,
        );
        bloc.add(MahasiswaEventLoadList(cari, 1));
        await tungguDaftar;

        final parameter = permintaan[indeksPermintaan]['parameter'];
        expect(parameter.containsKey('cari'), isFalse);
        expect(parameter['halaman'], '1');
        expect(parameter['per_halaman'], '10');
      }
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
      expect(permintaan.first['parameter']['halaman'], '1');
      expect(permintaan.first['parameter']['per_halaman'], '10');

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

    test('tidak mengirim pencarian dosen kosong atau whitespace', () async {
      for (final cari in ['', '   ']) {
        final indeksPermintaan = permintaan.length;
        final tungguDaftar = dosenBloc.stream.firstWhere(
          (state) => state is DosenStateLoadedList,
        );
        dosenBloc.add(DosenEventLoadList(cari, 1));
        await tungguDaftar;

        final parameter = permintaan[indeksPermintaan]['parameter'];
        expect(parameter.containsKey('cari'), isFalse);
        expect(parameter['halaman'], '1');
        expect(parameter['per_halaman'], '10');
      }
    });

    test(
      'menangani operasi CRUD mata kuliah dan daftar berparameter',
      () async {
        final tungguDaftar = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateLoadedList,
        );
        mataKuliahBloc.add(MataKuliahEventLoadList('Dasar', 2));
        final daftar = await tungguDaftar as MataKuliahStateLoadedList;

        expect(daftar.mataKuliah, hasLength(1));
        expect(daftar.mataKuliah.single.kodeMataKuliah, 'IF101');
        expect(daftar.halamanSaatIni, 2);
        expect(daftar.jumlahHalaman, 4);
        expect(permintaan.first['jalur'], '/api/mata-kuliah');
        expect(permintaan.first['parameter']['cari'], 'Dasar');
        expect(permintaan.first['parameter']['urutkan'], 'id');
        expect(permintaan.first['parameter']['arah'], 'asc');
        expect(permintaan.first['parameter']['per_halaman'], '10');
        expect(permintaan.first['parameter']['halaman'], '2');

        final tungguDetail = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateLoaded,
        );
        mataKuliahBloc.add(MataKuliahEventLoad('22'));
        final detail = await tungguDetail as MataKuliahStateLoaded;
        expect(detail.mataKuliah.id, 22);
        expect(permintaan[1]['jalur'], '/api/mata-kuliah/22');

        final tungguSimpan = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateSaved,
        );
        mataKuliahBloc.add(
          MataKuliahEventSave(
            MataKuliah(
              kodeMataKuliah: 'IF101',
              namaMataKuliah: 'Dasar Pemrograman',
              sks: 3,
            ),
          ),
        );
        final tersimpan = await tungguSimpan as MataKuliahStateSaved;
        expect(tersimpan.message, 'Data mata kuliah berhasil dibuat.');
        expect(permintaan[2]['metode'], 'POST');
        expect(jsonDecode(permintaan[2]['isi'])['kode_mata_kuliah'], 'IF101');
        expect(jsonDecode(permintaan[2]['isi'])['sks'], 3);

        final tungguUbah = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateUpdated,
        );
        mataKuliahBloc.add(
          MataKuliahEventUpdate(
            MataKuliah(
              id: 22,
              kodeMataKuliah: 'IF101',
              namaMataKuliah: 'Dasar Pemrograman Lanjutan',
              sks: 4,
            ),
          ),
        );
        final diubah = await tungguUbah as MataKuliahStateUpdated;
        expect(diubah.mataKuliah.id, 22);
        expect(diubah.mataKuliah.namaMataKuliah, 'Dasar Pemrograman Lanjutan');
        expect(permintaan[3]['metode'], 'PUT');
        expect(permintaan[3]['jalur'], '/api/mata-kuliah/22');
        expect(jsonDecode(permintaan[3]['isi'])['sks'], 4);

        final tungguHapus = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateDeleted,
        );
        mataKuliahBloc.add(MataKuliahEventDelete('22'));
        final terhapus = await tungguHapus as MataKuliahStateDeleted;
        expect(terhapus.message, 'Data mata kuliah berhasil dihapus.');
        expect(permintaan[4]['metode'], 'DELETE');
        expect(permintaan[4]['jalur'], '/api/mata-kuliah/22');

        final tungguKonflik = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateError,
        );
        mataKuliahBloc.add(MataKuliahEventDelete('99'));
        final konflik = await tungguKonflik as MataKuliahStateError;
        expect(konflik.message, 'Mata kuliah masih digunakan oleh absensi.');

        final tungguFallback = mataKuliahBloc.stream.firstWhere(
          (state) => state is MataKuliahStateError,
        );
        mataKuliahBloc.add(MataKuliahEventDelete('98'));
        final fallback = await tungguFallback as MataKuliahStateError;
        expect(fallback.message, contains('409'));
      },
    );

    test('tidak mengirim pencarian mata kuliah yang kosong', () async {
      final tungguDaftar = mataKuliahBloc.stream.firstWhere(
        (state) => state is MataKuliahStateLoadedList,
      );
      mataKuliahBloc.add(MataKuliahEventLoadList('   ', 1));
      await tungguDaftar;

      expect(permintaan.single['jalur'], '/api/mata-kuliah');
      expect(permintaan.single['parameter'].containsKey('cari'), isFalse);
      expect(permintaan.single['parameter']['urutkan'], 'id');
      expect(permintaan.single['parameter']['per_halaman'], '10');
    });

    test('menangani CRUD absensi, filter, relasi, dan error API', () async {
      final tungguOpsi = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateOptionsLoaded,
      );
      absensiBloc.add(AbsensiEventLoadOptions());
      final opsi = await tungguOpsi as AbsensiStateOptionsLoaded;
      expect(opsi.mahasiswa.single.id, 7);
      expect(opsi.dosen.single.id, 12);
      expect(opsi.mataKuliah.single.id, 22);
      expect(permintaan[0]['jalur'], '/api/mahasiswa');
      expect(permintaan[0]['parameter']['per_halaman'], '100');
      expect(permintaan[1]['jalur'], '/api/dosen');
      expect(permintaan[2]['jalur'], '/api/mata-kuliah');

      final tungguDaftar = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateLoadedList,
      );
      absensiBloc.add(
        AbsensiEventLoadList('Alya', 2, '2026-09-01', '7', '12', '22', 'Hadir'),
      );
      final daftar = await tungguDaftar as AbsensiStateLoadedList;
      expect(daftar.absensi.single.id, 44);
      expect(daftar.absensi.single.mahasiswa?.nama, 'Alya Putri');
      expect(daftar.absensi.single.dosen?.nama, 'Contoh Dosen');
      expect(daftar.absensi.single.mataKuliah?.kodeMataKuliah, 'IF101');
      expect(daftar.halamanSaatIni, 2);
      expect(daftar.jumlahHalaman, 3);
      expect(daftar.jumlahData, 21);
      expect(permintaan[3]['parameter'], {
        'urutkan': 'tanggal',
        'arah': 'desc',
        'per_halaman': '10',
        'halaman': '2',
        'cari': 'Alya',
        'tanggal': '2026-09-01',
        'mahasiswa_id': '7',
        'dosen_id': '12',
        'mata_kuliah_id': '22',
        'status': 'Hadir',
      });

      final tungguDetail = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateLoaded,
      );
      absensiBloc.add(AbsensiEventLoad('44'));
      final detail = await tungguDetail as AbsensiStateLoaded;
      expect(detail.absensi.id, 44);
      expect(permintaan[4]['jalur'], '/api/absensi/44');

      final absensi = Absensi(
        mahasiswaId: 7,
        dosenId: 12,
        mataKuliahId: 22,
        tanggal: '2026-09-01',
        pertemuan: 1,
        status: 'Hadir',
      );
      final tungguSimpan = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateSaved,
      );
      absensiBloc.add(AbsensiEventSave(absensi));
      final tersimpan = await tungguSimpan as AbsensiStateSaved;
      expect(tersimpan.message, 'Data absensi berhasil dibuat.');
      expect(permintaan[5]['metode'], 'POST');
      expect(permintaan[5]['jalur'], '/api/absensi');
      expect(jsonDecode(permintaan[5]['isi']), {
        'mahasiswa_id': 7,
        'dosen_id': 12,
        'mata_kuliah_id': 22,
        'tanggal': '2026-09-01',
        'pertemuan': 1,
        'status': 'Hadir',
        'keterangan': null,
      });

      final tungguUbah = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateUpdated,
      );
      absensiBloc.add(
        AbsensiEventUpdate(
          Absensi(
            id: 44,
            mahasiswaId: 7,
            dosenId: 12,
            mataKuliahId: 22,
            tanggal: '2026-09-02',
            pertemuan: 2,
            status: 'Izin',
            keterangan: 'Keperluan keluarga',
          ),
        ),
      );
      final diubah = await tungguUbah as AbsensiStateUpdated;
      expect(diubah.absensi.id, 44);
      expect(permintaan[6]['metode'], 'PUT');
      expect(permintaan[6]['jalur'], '/api/absensi/44');
      expect(jsonDecode(permintaan[6]['isi'])['mahasiswa_id'], 7);
      expect(jsonDecode(permintaan[6]['isi'])['dosen_id'], 12);
      expect(jsonDecode(permintaan[6]['isi'])['mata_kuliah_id'], 22);

      final tungguHapus = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateDeleted,
      );
      absensiBloc.add(AbsensiEventDelete('44'));
      final terhapus = await tungguHapus as AbsensiStateDeleted;
      expect(terhapus.message, 'Data absensi berhasil dihapus.');
      expect(permintaan[7]['metode'], 'DELETE');
      expect(permintaan[7]['jalur'], '/api/absensi/44');

      final tungguDuplikat = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateError,
      );
      absensiBloc.add(
        AbsensiEventSave(
          Absensi(
            mahasiswaId: 98,
            dosenId: 12,
            mataKuliahId: 22,
            tanggal: '2026-09-01',
            pertemuan: 1,
            status: 'Hadir',
          ),
        ),
      );
      final duplikat = await tungguDuplikat as AbsensiStateError;
      expect(duplikat.message, contains('sudah ada'));

      final tungguFallback = absensiBloc.stream.firstWhere(
        (state) => state is AbsensiStateError,
      );
      absensiBloc.add(
        AbsensiEventSave(
          Absensi(
            mahasiswaId: 99,
            dosenId: 12,
            mataKuliahId: 22,
            tanggal: '2026-09-01',
            pertemuan: 1,
            status: 'Hadir',
          ),
        ),
      );
      final fallback = await tungguFallback as AbsensiStateError;
      expect(fallback.message, contains('422'));
    });
  });
}
