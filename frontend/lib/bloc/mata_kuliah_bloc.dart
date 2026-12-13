import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:frontend/models/mata_kuliah.dart';

part '../event/mata_kuliah_event.dart';
part '../state/mata_kuliah_state.dart';

class MataKuliahBloc extends Bloc<MataKuliahEvent, MataKuliahState> {
  MataKuliahBloc() : super(MataKuliahStateInitial()) {
    final baseUrl = 'http://127.0.0.1:8000/api';
    final dio = Dio(BaseOptions(baseUrl: baseUrl));

    on<MataKuliahEventLoadList>((event, emit) async {
      try {
        emit(MataKuliahStateLoading());
        final parameter = <String, Object>{
          'urutkan': 'id',
          'arah': 'asc',
          'per_halaman': 10,
          'halaman': event.halaman,
        };
        if (event.cari.trim().isNotEmpty) {
          parameter['cari'] = event.cari.trim();
        }
        final response = await dio.get(
          '/mata-kuliah',
          queryParameters: parameter,
        );
        emit(
          MataKuliahStateLoadedList(
            (response.data['data'] as List)
                .map((data) => MataKuliah.fromJson(data))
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
          MataKuliahStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(MataKuliahStateError(e.toString()));
      }
    });

    on<MataKuliahEventLoad>((event, emit) async {
      try {
        emit(MataKuliahStateLoading());
        final response = await dio.get('/mata-kuliah/${event.id}');
        emit(MataKuliahStateLoaded(MataKuliah.fromJson(response.data['data'])));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          MataKuliahStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(MataKuliahStateError(e.toString()));
      }
    });

    on<MataKuliahEventSave>((event, emit) async {
      try {
        emit(MataKuliahStateLoading());
        final response = await dio.post(
          '/mata-kuliah',
          data: event.mataKuliah.toJson(),
        );
        emit(MataKuliahStateSaved(response.data['pesan']));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          MataKuliahStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(MataKuliahStateError(e.toString()));
      }
    });

    on<MataKuliahEventUpdate>((event, emit) async {
      try {
        emit(MataKuliahStateLoading());
        final response = await dio.put(
          '/mata-kuliah/${event.mataKuliah.id}',
          data: event.mataKuliah.toJson(),
        );
        emit(
          MataKuliahStateUpdated(MataKuliah.fromJson(response.data['data'])),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          MataKuliahStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(MataKuliahStateError(e.toString()));
      }
    });

    on<MataKuliahEventDelete>((event, emit) async {
      try {
        emit(MataKuliahStateLoading());
        await dio.delete('/mata-kuliah/${event.id}');
        emit(MataKuliahStateDeleted('Data mata kuliah berhasil dihapus.'));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          MataKuliahStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(MataKuliahStateError(e.toString()));
      }
    });
  }
}
