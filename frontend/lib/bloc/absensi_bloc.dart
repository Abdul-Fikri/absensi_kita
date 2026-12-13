import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:frontend/models/absensi.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/models/mata_kuliah.dart';
import 'package:meta/meta.dart';

part '../event/absensi_event.dart';
part '../state/absensi_state.dart';

class AbsensiBloc extends Bloc<AbsensiEvent, AbsensiState> {
  final List<Mahasiswa> daftarMahasiswa = [];
  final List<Dosen> daftarDosen = [];
  final List<MataKuliah> daftarMataKuliah = [];
  bool dataRelasiDimuat = false;

  AbsensiBloc() : super(AbsensiStateInitial()) {
    final baseUrl = 'http://127.0.0.1:8000/api';
    final dio = Dio(BaseOptions(baseUrl: baseUrl));

    on<AbsensiEventLoadOptions>((event, emit) async {
      try {
        emit(AbsensiStateOptionsLoading());

        final mahasiswa = <Mahasiswa>[];
        var halamanMahasiswa = 1;
        var jumlahHalamanMahasiswa = 1;
        while (halamanMahasiswa <= jumlahHalamanMahasiswa) {
          final response = await dio.get(
            '/mahasiswa',
            queryParameters: {
              'urutkan': 'nama',
              'arah': 'asc',
              'per_halaman': 100,
              'halaman': halamanMahasiswa,
            },
          );
          mahasiswa.addAll(
            (response.data['data'] as List).map(
              (data) => Mahasiswa.fromJson(data),
            ),
          );
          jumlahHalamanMahasiswa =
              response.data['halaman']['jumlah_halaman'] as int;
          halamanMahasiswa++;
        }

        final dosen = <Dosen>[];
        var halamanDosen = 1;
        var jumlahHalamanDosen = 1;
        while (halamanDosen <= jumlahHalamanDosen) {
          final response = await dio.get(
            '/dosen',
            queryParameters: {
              'urutkan': 'nama',
              'arah': 'asc',
              'per_halaman': 100,
              'halaman': halamanDosen,
            },
          );
          dosen.addAll(
            (response.data['data'] as List).map((data) => Dosen.fromJson(data)),
          );
          jumlahHalamanDosen =
              response.data['halaman']['jumlah_halaman'] as int;
          halamanDosen++;
        }

        final mataKuliah = <MataKuliah>[];
        var halamanMataKuliah = 1;
        var jumlahHalamanMataKuliah = 1;
        while (halamanMataKuliah <= jumlahHalamanMataKuliah) {
          final response = await dio.get(
            '/mata-kuliah',
            queryParameters: {
              'urutkan': 'nama_mata_kuliah',
              'arah': 'asc',
              'per_halaman': 100,
              'halaman': halamanMataKuliah,
            },
          );
          mataKuliah.addAll(
            (response.data['data'] as List).map(
              (data) => MataKuliah.fromJson(data),
            ),
          );
          jumlahHalamanMataKuliah =
              response.data['halaman']['jumlah_halaman'] as int;
          halamanMataKuliah++;
        }

        daftarMahasiswa
          ..clear()
          ..addAll(mahasiswa);
        daftarDosen
          ..clear()
          ..addAll(dosen);
        daftarMataKuliah
          ..clear()
          ..addAll(mataKuliah);
        dataRelasiDimuat = true;
        emit(
          AbsensiStateOptionsLoaded(
            daftarMahasiswa,
            daftarDosen,
            daftarMataKuliah,
          ),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          AbsensiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(AbsensiStateError(e.toString()));
      }
    });

    on<AbsensiEventLoadList>((event, emit) async {
      try {
        emit(AbsensiStateLoading());
        final parameter = <String, dynamic>{
          'urutkan': 'tanggal',
          'arah': 'desc',
          'per_halaman': 10,
          'halaman': event.halaman,
        };
        if (event.cari.trim().isNotEmpty) {
          parameter['cari'] = event.cari.trim();
        }
        if (event.tanggal.trim().isNotEmpty) {
          parameter['tanggal'] = event.tanggal.trim();
        }
        if (event.mahasiswaId.trim().isNotEmpty) {
          parameter['mahasiswa_id'] = event.mahasiswaId.trim();
        }
        if (event.dosenId.trim().isNotEmpty) {
          parameter['dosen_id'] = event.dosenId.trim();
        }
        if (event.mataKuliahId.trim().isNotEmpty) {
          parameter['mata_kuliah_id'] = event.mataKuliahId.trim();
        }
        if (event.status.trim().isNotEmpty) {
          parameter['status'] = event.status.trim();
        }
        final response = await dio.get('/absensi', queryParameters: parameter);
        emit(
          AbsensiStateLoadedList(
            (response.data['data'] as List)
                .map((data) => Absensi.fromJson(data))
                .toList(),
            response.data['halaman']['halaman_saat_ini'],
            response.data['halaman']['jumlah_halaman'],
            response.data['halaman']['jumlah_data'],
          ),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          AbsensiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(AbsensiStateError(e.toString()));
      }
    });

    on<AbsensiEventLoad>((event, emit) async {
      try {
        emit(AbsensiStateLoading());
        final response = await dio.get('/absensi/${event.id}');
        emit(AbsensiStateLoaded(Absensi.fromJson(response.data['data'])));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          AbsensiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(AbsensiStateError(e.toString()));
      }
    });

    on<AbsensiEventSave>((event, emit) async {
      try {
        emit(AbsensiStateLoading());
        final response = await dio.post(
          '/absensi',
          data: event.absensi.toJson(),
        );
        emit(AbsensiStateSaved(response.data['pesan']));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          AbsensiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(AbsensiStateError(e.toString()));
      }
    });

    on<AbsensiEventUpdate>((event, emit) async {
      try {
        emit(AbsensiStateLoading());
        final response = await dio.put(
          '/absensi/${event.absensi.id}',
          data: event.absensi.toJson(),
        );
        emit(AbsensiStateUpdated(Absensi.fromJson(response.data['data'])));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          AbsensiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(AbsensiStateError(e.toString()));
      }
    });

    on<AbsensiEventDelete>((event, emit) async {
      try {
        emit(AbsensiStateLoading());
        await dio.delete('/absensi/${event.id}');
        emit(AbsensiStateDeleted('Data absensi berhasil dihapus.'));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          AbsensiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(AbsensiStateError(e.toString()));
      }
    });
  }
}
