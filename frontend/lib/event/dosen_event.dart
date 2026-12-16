part of '../bloc/dosen_bloc.dart';

@immutable
sealed class DosenEvent {}

class DosenEventLoadList extends DosenEvent {
  final int halaman;

  DosenEventLoadList(this.halaman);
}

class DosenEventLoad extends DosenEvent {
  final String id;

  DosenEventLoad(this.id);
}

class DosenEventSave extends DosenEvent {
  final Dosen dosen;

  DosenEventSave(this.dosen);
}

class DosenEventUpdate extends DosenEvent {
  final Dosen dosen;

  DosenEventUpdate(this.dosen);
}

class DosenEventDelete extends DosenEvent {
  final String id;

  DosenEventDelete(this.id);
}
