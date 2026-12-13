import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:meta/meta.dart';
import 'package:frontend/models/mahasiswa.dart';

part '../event/mahasiswa_event.dart';
part '../state/mahasiswa_state.dart';

class MahasiswaBloc extends Bloc<MahasiswaEvent, MahasiswaState> {
  MahasiswaBloc() : super(MahasiswaStateInitial()) {
    final baseUrl = 'http://127.0.0.1:8000/api';
    final dio = Dio(BaseOptions(baseUrl: baseUrl));

    on<MahasiswaEventLoadList>((event, emit) async {
      try {
        emit(MahasiswaStateLoading());
        final parameter = <String, Object>{
          'halaman': event.halaman,
          'per_halaman': 10,
        };
        if (event.cari.trim().isNotEmpty) {
          parameter['cari'] = event.cari.trim();
        }
        final response = await dio.get(
          '/mahasiswa',
          queryParameters: parameter,
        );
        emit(
          MahasiswaStateLoadedList(
            (response.data['data'] as List)
                .map((data) => Mahasiswa.fromJson(data))
                .toList(),
            response.data['halaman']['halaman_saat_ini'],
            response.data['halaman']['jumlah_halaman'],
            response.data['halaman']['jumlah_data'],
          ),
        );
      } catch (e) {
        emit(MahasiswaStateError(e.toString()));
      }
    });

    on<MahasiswaEventLoad>((event, emit) async {
      try {
        emit(MahasiswaStateLoading());
        final response = await dio.get('/mahasiswa/${event.id}');
        emit(MahasiswaStateLoaded(Mahasiswa.fromJson(response.data['data'])));
      } catch (e) {
        emit(MahasiswaStateError(e.toString()));
      }
    });

    on<MahasiswaEventSave>((event, emit) async {
      try {
        emit(MahasiswaStateLoading());
        final response = await dio.post(
          '/mahasiswa',
          data: event.mahasiswa.toJson(),
        );
        emit(MahasiswaStateSaved(response.data['pesan']));
      } catch (e) {
        emit(MahasiswaStateError(e.toString()));
      }
    });

    on<MahasiswaEventUpdate>((event, emit) async {
      try {
        emit(MahasiswaStateLoading());
        final response = await dio.put(
          '/mahasiswa/${event.mahasiswa.id}',
          data: event.mahasiswa.toJson(),
        );
        emit(MahasiswaStateUpdated(Mahasiswa.fromJson(response.data['data'])));
      } catch (e) {
        emit(MahasiswaStateError(e.toString()));
      }
    });

    on<MahasiswaEventDelete>((event, emit) async {
      try {
        emit(MahasiswaStateLoading());
        await dio.delete('/mahasiswa/${event.id}');
        emit(MahasiswaStateDeleted('Data mahasiswa berhasil dihapus.'));
      } catch (e) {
        emit(MahasiswaStateError(e.toString()));
      }
    });
  }
}
