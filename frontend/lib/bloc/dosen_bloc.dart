import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:frontend/models/dosen.dart';

part '../event/dosen_event.dart';
part '../state/dosen_state.dart';

class DosenBloc extends Bloc<DosenEvent, DosenState> {
  DosenBloc() : super(DosenStateInitial()) {
    final baseUrl = 'http://127.0.0.1:8000/api';
    final dio = Dio(BaseOptions(baseUrl: baseUrl));

    on<DosenEventLoadList>((event, emit) async {
      try {
        emit(DosenStateLoading());
        final parameter = <String, Object>{
          'halaman': event.halaman,
          'per_halaman': 10,
        };
        if (event.cari.trim().isNotEmpty) {
          parameter['cari'] = event.cari.trim();
        }
        final response = await dio.get('/dosen', queryParameters: parameter);
        emit(
          DosenStateLoadedList(
            (response.data['data'] as List)
                .map((data) => Dosen.fromJson(data))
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
          DosenStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(DosenStateError(e.toString()));
      }
    });

    on<DosenEventLoad>((event, emit) async {
      try {
        emit(DosenStateLoading());
        final response = await dio.get('/dosen/${event.id}');
        emit(DosenStateLoaded(Dosen.fromJson(response.data['data'])));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          DosenStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(DosenStateError(e.toString()));
      }
    });

    on<DosenEventSave>((event, emit) async {
      try {
        emit(DosenStateLoading());
        final response = await dio.post('/dosen', data: event.dosen.toJson());
        emit(DosenStateSaved(response.data['pesan']));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          DosenStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(DosenStateError(e.toString()));
      }
    });

    on<DosenEventUpdate>((event, emit) async {
      try {
        emit(DosenStateLoading());
        final response = await dio.put(
          '/dosen/${event.dosen.id}',
          data: event.dosen.toJson(),
        );
        emit(DosenStateUpdated(Dosen.fromJson(response.data['data'])));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          DosenStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(DosenStateError(e.toString()));
      }
    });

    on<DosenEventDelete>((event, emit) async {
      try {
        emit(DosenStateLoading());
        await dio.delete('/dosen/${event.id}');
        emit(DosenStateDeleted('Data dosen berhasil dihapus.'));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;
        emit(
          DosenStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(DosenStateError(e.toString()));
      }
    });
  }
}
