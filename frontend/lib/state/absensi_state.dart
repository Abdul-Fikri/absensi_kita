part of '../bloc/absensi_bloc.dart';

@immutable
sealed class AbsensiState {}

final class AbsensiStateInitial extends AbsensiState {}

final class AbsensiStateOptionsLoading extends AbsensiState {}

final class AbsensiStateOptionsLoaded extends AbsensiState {
  final List<Mahasiswa> mahasiswa;
  final List<Dosen> dosen;
  final List<MataKuliah> mataKuliah;

  AbsensiStateOptionsLoaded(this.mahasiswa, this.dosen, this.mataKuliah);
}

final class AbsensiStateLoading extends AbsensiState {}

final class AbsensiStateLoadedList extends AbsensiState {
  final List<Absensi> absensi;
  final int halamanSaatIni;
  final int jumlahHalaman;
  final int jumlahData;

  AbsensiStateLoadedList(
    this.absensi,
    this.halamanSaatIni,
    this.jumlahHalaman,
    this.jumlahData,
  );
}

final class AbsensiStateLoaded extends AbsensiState {
  final Absensi absensi;

  AbsensiStateLoaded(this.absensi);
}

final class AbsensiStateError extends AbsensiState {
  final String message;

  AbsensiStateError(this.message);
}

final class AbsensiStateSaved extends AbsensiState {
  final String message;

  AbsensiStateSaved(this.message);
}

final class AbsensiStateDeleted extends AbsensiState {
  final String message;

  AbsensiStateDeleted(this.message);
}

final class AbsensiStateUpdated extends AbsensiState {
  final Absensi absensi;

  AbsensiStateUpdated(this.absensi);
}
