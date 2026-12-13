import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';

void main() {
  group('MahasiswaBloc', () {
    late _AdapterApi adapter;
    late MahasiswaBloc bloc;

    setUp(() {
      adapter = _AdapterApi();
      final dio = Dio(
        BaseOptions(
          baseUrl: 'http://127.0.0.1:8000/api',
          headers: const {'Accept': 'application/json'},
        ),
      )..httpClientAdapter = adapter;
      bloc = MahasiswaBloc(dio: dio);
    });

    tearDown(() async {
      await bloc.close();
    });

    test('menangani operasi daftar, detail, tambah, ubah, dan hapus', () async {
      final tungguDaftar = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateDaftarTerambil,
      );
      bloc.add(const MahasiswaEventMuatDaftar(cari: 'Alya', halaman: 2));
      final daftar = await tungguDaftar as MahasiswaStateDaftarTerambil;

      expect(daftar.daftar, hasLength(1));
      expect(daftar.daftar.single.nama, 'Alya Putri');
      expect(daftar.halamanSaatIni, 2);
      expect(daftar.jumlahHalaman, 3);
      expect(adapter.permintaan.first.uri.queryParameters['cari'], 'Alya');
      expect(adapter.permintaan.first.uri.queryParameters['halaman'], '2');

      final tungguDetail = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateDetailTerambil,
      );
      bloc.add(const MahasiswaEventMuatDetail(7));
      final detail = await tungguDetail as MahasiswaStateDetailTerambil;
      expect(detail.mahasiswa.id, 7);
      expect(adapter.permintaan[1].path, '/mahasiswa/7');

      const mahasiswa = Mahasiswa(
        nim: '2024001',
        nama: 'Alya Putri',
        programStudi: 'Informatika',
        angkatan: 2024,
      );

      final tungguSimpan = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateTersimpan,
      );
      bloc.add(const MahasiswaEventSimpan(mahasiswa));
      final tersimpan = await tungguSimpan as MahasiswaStateTersimpan;
      expect(tersimpan.pesan, 'Data mahasiswa berhasil dibuat.');
      expect(adapter.permintaan[2].method, 'POST');
      expect(adapter.permintaan[2].path, '/mahasiswa');

      final tungguUbah = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateDiubah,
      );
      bloc.add(const MahasiswaEventUbah(id: 7, mahasiswa: mahasiswa));
      final diubah = await tungguUbah as MahasiswaStateDiubah;
      expect(diubah.id, 7);
      expect(adapter.permintaan[3].method, 'PUT');
      expect(adapter.permintaan[3].path, '/mahasiswa/7');

      final tungguHapus = bloc.stream.firstWhere(
        (state) => state is MahasiswaStateTerhapus,
      );
      bloc.add(const MahasiswaEventHapus(7));
      final terhapus = await tungguHapus as MahasiswaStateTerhapus;
      expect(terhapus.pesan, 'Data mahasiswa berhasil dihapus.');
      expect(adapter.permintaan[4].method, 'DELETE');
      expect(adapter.permintaan[4].path, '/mahasiswa/7');
    });
  });
}

class _AdapterApi implements HttpClientAdapter {
  final List<RequestOptions> permintaan = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    permintaan.add(options);

    final mahasiswa = {
      'id': 7,
      'nim': '2024001',
      'nama': 'Alya Putri',
      'program_studi': 'Informatika',
      'angkatan': 2024,
    };

    if (options.method == 'DELETE') {
      return ResponseBody.fromString('', 204);
    }

    if (options.method == 'GET' && options.path == '/mahasiswa') {
      return _respons(200, {
        'pesan': 'Daftar mahasiswa berhasil ditemukan.',
        'data': [mahasiswa],
        'halaman': {
          'halaman_saat_ini': 2,
          'jumlah_halaman': 3,
          'data_per_halaman': 10,
          'jumlah_data': 21,
        },
      });
    }

    if (options.method == 'POST') {
      return _respons(201, {
        'pesan': 'Data mahasiswa berhasil dibuat.',
        'data': mahasiswa,
      });
    }

    if (options.method == 'PUT') {
      return _respons(200, {
        'pesan': 'Data mahasiswa berhasil diperbarui.',
        'data': mahasiswa,
      });
    }

    return _respons(200, {
      'pesan': 'Data mahasiswa berhasil ditemukan.',
      'data': mahasiswa,
    });
  }

  ResponseBody _respons(int kode, Map<String, dynamic> data) {
    return ResponseBody.fromString(
      jsonEncode(data),
      kode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
