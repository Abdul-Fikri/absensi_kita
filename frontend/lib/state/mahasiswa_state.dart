part of '../bloc/mahasiswa_bloc.dart';

@immutable
sealed class MahasiswaState {}

class MahasiswaStateInitial extends MahasiswaState {}

class MahasiswaStateLoadedList extends MahasiswaState {
  final List<Mahasiswa> mahasiswa;
  final int halamanSaatIni;
  final int jumlahHalaman;
  final int jumlahData;

  MahasiswaStateLoadedList(
    this.mahasiswa,
    this.halamanSaatIni,
    this.jumlahHalaman,
    this.jumlahData,
  );
}

class MahasiswaStateLoaded extends MahasiswaState {
  final Mahasiswa mahasiswa;

  MahasiswaStateLoaded(this.mahasiswa);
}

class MahasiswaStateLoading extends MahasiswaState {}

class MahasiswaStateError extends MahasiswaState {
  final String message;

  MahasiswaStateError(this.message);
}

class MahasiswaStateSaved extends MahasiswaState {
  final String message;

  MahasiswaStateSaved(this.message);
}

class MahasiswaStateDeleted extends MahasiswaState {
  final String message;

  MahasiswaStateDeleted(this.message);
}

class MahasiswaStateUpdated extends MahasiswaState {
  final Mahasiswa mahasiswa;

  MahasiswaStateUpdated(this.mahasiswa);
}
