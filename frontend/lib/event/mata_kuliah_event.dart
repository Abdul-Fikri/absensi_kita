part of '../bloc/mata_kuliah_bloc.dart';

@immutable
sealed class MataKuliahEvent {}

class MataKuliahEventLoadList extends MataKuliahEvent {
  MataKuliahEventLoadList();
}

class MataKuliahEventLoad extends MataKuliahEvent {
  final String id;

  MataKuliahEventLoad(this.id);
}

class MataKuliahEventSave extends MataKuliahEvent {
  final MataKuliah mataKuliah;

  MataKuliahEventSave(this.mataKuliah);
}

class MataKuliahEventUpdate extends MataKuliahEvent {
  final MataKuliah mataKuliah;

  MataKuliahEventUpdate(this.mataKuliah);
}

class MataKuliahEventDelete extends MataKuliahEvent {
  final String id;

  MataKuliahEventDelete(this.id);
}
