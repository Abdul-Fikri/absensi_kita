part of '../bloc/jadwal_matakuliah_bloc.dart';



@immutable
sealed class JadwalMatakuliahState {}

final class JadwalMatakuliahStateInitial extends JadwalMatakuliahState {}

final class JadwalMatakuliahStateLoadedList extends JadwalMatakuliahState {
  final List<JadwalMatakuliah> jadwalMatakuliah;

  JadwalMatakuliahStateLoadedList(this.jadwalMatakuliah);
}

final class JadwalMatakuliahStateLoaded extends JadwalMatakuliahState {
  final JadwalMatakuliah jadwalMatakuliah;

  JadwalMatakuliahStateLoaded(this.jadwalMatakuliah);
}

final class JadwalMatakuliahStateLoading extends JadwalMatakuliahState {}

final class JadwalMatakuliahStateError extends JadwalMatakuliahState {
  final String message;

  JadwalMatakuliahStateError(this.message);
}

final class JadwalMatakuliahStateSaved extends JadwalMatakuliahState {
  final String message;

  JadwalMatakuliahStateSaved(this.message);
}

final class JadwalMatakuliahStateDeleted extends JadwalMatakuliahState {
  final String message;

  JadwalMatakuliahStateDeleted(this.message);
}

final class JadwalMatakuliahUpdated extends JadwalMatakuliahState {
  final String message;

  JadwalMatakuliahUpdated(this.message);
}
