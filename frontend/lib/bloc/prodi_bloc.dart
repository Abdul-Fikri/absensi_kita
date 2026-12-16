
import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:frontend/models/prodi.dart';

part '../event/prodi_event.dart';
part '../state/prodi_state.dart';

class ProdiBloc extends Bloc<ProdiEvent, ProdiState> {
  ProdiBloc() : super(ProdiStateInitial()) {
    final baseUrl = 'http://127.0.0.1:8000/api';
    final dio = Dio(BaseOptions(baseUrl: baseUrl));

    on<ProdiEventLoadList>((event, emit) async {
      try {
        emit(ProdiStateLoading());

        final response = await dio.get('/prodi');

        emit(
          ProdiStateLoadedList(
            (response.data['data'] as List)
                .map((data) => Prodi.fromJson(data))
                .toList(),
          ),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;

        emit(
          ProdiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(ProdiStateError(e.toString()));
      }
    });

    on<ProdiEventLoad>((event, emit) async {
      try {
        emit(ProdiStateLoading());

        final response = await dio.get('/prodi/${event.id}');

        emit(
          ProdiStateLoaded(
            Prodi.fromJson(response.data['data']),
          ),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;

        emit(
          ProdiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(ProdiStateError(e.toString()));
      }
    });

    on<ProdiEventSave>((event, emit) async {
      try {
        emit(ProdiStateLoading());

        final response = await dio.post(
          '/prodi',
          data: event.prodi.toJson(),
        );

        emit(ProdiStateSaved(response.data['pesan']));
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;

        emit(
          ProdiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(ProdiStateError(e.toString()));
      }
    });

    on<ProdiEventUpdate>((event, emit) async {
      try {
        emit(ProdiStateLoading());

        final response = await dio.put(
          '/prodi/${event.prodi.id}',
          data: event.prodi.toJson(),
        );

        emit(
          ProdiStateUpdated(
            Prodi.fromJson(response.data['data']),
          ),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;

        emit(
          ProdiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(ProdiStateError(e.toString()));
      }
    });

    on<ProdiEventDelete>((event, emit) async {
      try {
        emit(ProdiStateLoading());

        await dio.delete('/prodi/${event.id}');

        emit(
          ProdiStateDeleted('Data prodi berhasil dihapus.'),
        );
      } on DioException catch (e) {
        final responseData = e.response?.data;
        final pesan = responseData is Map ? responseData['pesan'] : null;

        emit(
          ProdiStateError(
            pesan is String && pesan.isNotEmpty ? pesan : e.toString(),
          ),
        );
      } catch (e) {
        emit(ProdiStateError(e.toString()));
      }
    });
  }
}
