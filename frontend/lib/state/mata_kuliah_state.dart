part of '../bloc/mata_kuliah_bloc.dart';

@immutable
sealed class MataKuliahState {}

final class MataKuliahStateInitial extends MataKuliahState {}

final class MataKuliahStateLoadedList extends MataKuliahState {
  final List<MataKuliah> mataKuliah;
  final int halamanSaatIni;
  final int jumlahHalaman;
  final int jumlahData;

  MataKuliahStateLoadedList(
    this.mataKuliah,
    this.halamanSaatIni,
    this.jumlahHalaman,
    this.jumlahData,
  );
}

final class MataKuliahStateLoaded extends MataKuliahState {
  final MataKuliah mataKuliah;

  MataKuliahStateLoaded(this.mataKuliah);
}

final class MataKuliahStateLoading extends MataKuliahState {}

final class MataKuliahStateError extends MataKuliahState {
  final String message;

  MataKuliahStateError(this.message);
}

final class MataKuliahStateSaved extends MataKuliahState {
  final String message;

  MataKuliahStateSaved(this.message);
}

final class MataKuliahStateDeleted extends MataKuliahState {
  final String message;

  MataKuliahStateDeleted(this.message);
}

final class MataKuliahStateUpdated extends MataKuliahState {
  final MataKuliah mataKuliah;

  MataKuliahStateUpdated(this.mataKuliah);
}
