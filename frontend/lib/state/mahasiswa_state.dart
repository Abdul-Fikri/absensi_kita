part of '../bloc/mahasiswa_bloc.dart';

@immutable
sealed class MahasiswaState {}

final class MahasiswaStateInitial extends MahasiswaState {}

final class MahasiswaStateLoadedList extends MahasiswaState {
  final List<Mahasiswa> mahasiswa;


  MahasiswaStateLoadedList(
    this.mahasiswa,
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
