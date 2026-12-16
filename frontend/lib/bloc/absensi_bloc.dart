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

        final responseMahasiswa = await dio.get('/mahasiswa');
        final mahasiswa = (responseMahasiswa.data['data'] as List)
            .map((data) => Mahasiswa.fromJson(data))
            .toList();

        final responseDosen = await dio.get('/dosen');
        final dosen = (responseDosen.data['data'] as List)
            .map((data) => Dosen.fromJson(data))
            .toList();

        final responseMataKuliah = await dio.get('/mata-kuliah');
        final mataKuliah = (responseMataKuliah.data['data'] as List)
            .map((data) => MataKuliah.fromJson(data))
            .toList();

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
        final response = await dio.get('/absensi');
        emit(
          AbsensiStateLoadedList(
            (response.data['data'] as List)
                .map((data) => Absensi.fromJson(data))
                .toList(),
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
