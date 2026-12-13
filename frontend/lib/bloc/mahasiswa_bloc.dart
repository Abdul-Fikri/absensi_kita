import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';

part '../event/mahasiswa_event.dart';
part '../state/mahasiswa_state.dart';

class MahasiswaBloc extends Bloc<MahasiswaEvent, MahasiswaState> {
  MahasiswaBloc({Dio? dio})
    : super(const MahasiswaStateAwal()) {
    final dioApi =
        dio ??
        Dio(
          BaseOptions(
            baseUrl: 'http://127.0.0.1:8000/api',
            headers: const {'Accept': 'application/json'},
          ),
        );

    on<MahasiswaEventMuatDaftar>((event, emit) async {
      emit(const MahasiswaStateMemuat());

      try {
        final response = await dioApi.get(
          '/mahasiswa',
          queryParameters: {
            'cari': event.cari,
            'halaman': event.halaman,
            'per_halaman': 10,
          },
        );
        final isi = _peta(response.data);
        final daftar = isi['data'];
        final informasiHalaman = _peta(isi['halaman']);

        if (daftar is! List) {
          throw const FormatException('Daftar mahasiswa dari API tidak valid.');
        }

        emit(
          MahasiswaStateDaftarTerambil(
            daftar
                .map((data) => Mahasiswa.fromJson(_peta(data)))
                .toList(growable: false),
            halamanSaatIni: _bilangan(informasiHalaman['halaman_saat_ini']),
            jumlahHalaman: _bilangan(informasiHalaman['jumlah_halaman']),
            jumlahData: _bilangan(informasiHalaman['jumlah_data']),
            cari: event.cari,
          ),
        );
      } on DioException catch (kesalahan) {
        emit(MahasiswaStateGagal(_pesanKesalahan(kesalahan)));
      } on FormatException catch (kesalahan) {
        emit(MahasiswaStateGagal(kesalahan.message));
      }
    });

    on<MahasiswaEventMuatDetail>((event, emit) async {
      emit(const MahasiswaStateMemuat());

      try {
        final response = await dioApi.get('/mahasiswa/${event.id}');
        emit(
          MahasiswaStateDetailTerambil(
            Mahasiswa.fromJson(_dataResponse(response.data)),
          ),
        );
      } on DioException catch (kesalahan) {
        emit(MahasiswaStateGagal(_pesanKesalahan(kesalahan)));
      } on FormatException catch (kesalahan) {
        emit(MahasiswaStateGagal(kesalahan.message));
      }
    });

    on<MahasiswaEventSimpan>((event, emit) async {
      emit(const MahasiswaStateMemuat());

      try {
        final response = await dioApi.post(
          '/mahasiswa',
          data: event.mahasiswa.toJson(),
        );
        final isi = _peta(response.data);
        Mahasiswa.fromJson(_dataResponse(isi));
        emit(
          MahasiswaStateTersimpan(
            _pesanRespons(isi, 'Data mahasiswa berhasil ditambahkan.'),
          ),
        );
      } on DioException catch (kesalahan) {
        emit(MahasiswaStateGagal(_pesanKesalahan(kesalahan)));
      } on FormatException catch (kesalahan) {
        emit(MahasiswaStateGagal(kesalahan.message));
      }
    });

    on<MahasiswaEventUbah>((event, emit) async {
      emit(const MahasiswaStateMemuat());

      try {
        final response = await dioApi.put(
          '/mahasiswa/${event.id}',
          data: event.mahasiswa.toJson(),
        );
        final isi = _peta(response.data);
        Mahasiswa.fromJson(_dataResponse(isi));
        emit(
          MahasiswaStateDiubah(
            _pesanRespons(isi, 'Data mahasiswa berhasil diperbarui.'),
            event.id,
          ),
        );
      } on DioException catch (kesalahan) {
        emit(MahasiswaStateGagal(_pesanKesalahan(kesalahan)));
      } on FormatException catch (kesalahan) {
        emit(MahasiswaStateGagal(kesalahan.message));
      }
    });

    on<MahasiswaEventHapus>((event, emit) async {
      emit(const MahasiswaStateMemuat());

      try {
        await dioApi.delete('/mahasiswa/${event.id}');
        emit(const MahasiswaStateTerhapus('Data mahasiswa berhasil dihapus.'));
      } on DioException catch (kesalahan) {
        emit(MahasiswaStateGagal(_pesanKesalahan(kesalahan)));
      }
    });
  }

  static Map<String, dynamic> _peta(Object? nilai) {
    if (nilai is Map<String, dynamic>) {
      return nilai;
    }
    if (nilai is Map) {
      return Map<String, dynamic>.from(nilai);
    }
    throw const FormatException('Format respons API tidak valid.');
  }

  static Map<String, dynamic> _dataResponse(Object? nilai) {
    final data = _peta(nilai)['data'];
    return _peta(data);
  }

  static int _bilangan(Object? nilai) {
    if (nilai is int) {
      return nilai;
    }
    if (nilai is String) {
      final hasil = int.tryParse(nilai);
      if (hasil != null) {
        return hasil;
      }
    }
    throw const FormatException('Informasi halaman dari API tidak valid.');
  }

  static String _pesanRespons(Map<String, dynamic> isi, String pesanBawaan) {
    final pesan = isi['pesan'];
    return pesan is String ? pesan : pesanBawaan;
  }

  static String _pesanKesalahan(DioException kesalahan) {
    final isi = kesalahan.response?.data;

    if (isi is Map) {
      final pesan = isi['pesan'];
      final kesalahanValidasi = isi['kesalahan'];
      final daftarPesan = <String>[];

      if (kesalahanValidasi is Map) {
        for (final nilai in kesalahanValidasi.values) {
          if (nilai is List) {
            daftarPesan.addAll(nilai.whereType<String>());
          }
        }
      }

      if (pesan is String && daftarPesan.isNotEmpty) {
        return '$pesan: ${daftarPesan.join(' ')}';
      }
      if (pesan is String) {
        return pesan;
      }
    }

    return kesalahan.message ?? 'Tidak dapat terhubung ke server.';
  }
}
