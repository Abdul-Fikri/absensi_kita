part of '../bloc/mahasiswa_bloc.dart';

@immutable
sealed class MahasiswaState {}

final class MahasiswaStateInitial extends MahasiswaState {}

final class MahasiswaStateLoadedList extends MahasiswaState {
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

final class MahasiswaStateLoaded extends MahasiswaState {
  final Mahasiswa mahasiswa;

  MahasiswaStateLoaded(this.mahasiswa);
}

final class MahasiswaStateLoading extends MahasiswaState {}

final class MahasiswaStateError extends MahasiswaState {
  final String message;

  MahasiswaStateError(this.message);
}

final class MahasiswaStateSaved extends MahasiswaState {
  final String message;

  MahasiswaStateSaved(this.message);
}

final class MahasiswaStateDeleted extends MahasiswaState {
  final String message;

  MahasiswaStateDeleted(this.message);
}

final class MahasiswaStateUpdated extends MahasiswaState {
  final Mahasiswa mahasiswa;

  MahasiswaStateUpdated(this.mahasiswa);
}
