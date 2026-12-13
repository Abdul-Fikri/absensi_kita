part of '../bloc/dosen_bloc.dart';

@immutable
sealed class DosenState {}

final class DosenStateInitial extends DosenState {}

final class DosenStateLoadedList extends DosenState {
  final List<Dosen> dosen;
  final int halamanSaatIni;
  final int jumlahHalaman;
  final int jumlahData;

  DosenStateLoadedList(
    this.dosen,
    this.halamanSaatIni,
    this.jumlahHalaman,
    this.jumlahData,
  );
}

final class DosenStateLoaded extends DosenState {
  final Dosen dosen;

  DosenStateLoaded(this.dosen);
}

final class DosenStateLoading extends DosenState {}

final class DosenStateError extends DosenState {
  final String message;

  DosenStateError(this.message);
}

final class DosenStateSaved extends DosenState {
  final String message;

  DosenStateSaved(this.message);
}

final class DosenStateDeleted extends DosenState {
  final String message;

  DosenStateDeleted(this.message);
}

final class DosenStateUpdated extends DosenState {
  final Dosen dosen;

  DosenStateUpdated(this.dosen);
}
