
part of '../bloc/dosen_bloc.dart';

@immutable
sealed class ProdiEvent {}

class ProdiEventLoadList extends ProdiEvent {
  ProdiEventLoadList();
}

class ProdiEventLoad extends ProdiEvent {
  final String id;

  ProdiEventLoad(this.id);
}

class ProdiEventSave extends ProdiEvent {
  final Dosen dosen;

  ProdiEventSave(this.dosen);
}

class ProdiEventUpdate extends ProdiEvent {
  final Dosen dosen;

  ProdiEventUpdate(this.dosen);
}

class ProdiEventDelete extends ProdiEvent {
  final String id;

  ProdiEventDelete(this.id);
}
