
part of '../bloc/prodi_bloc.dart';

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
  final Prodi prodi;

  ProdiEventSave(this.prodi);
}

class ProdiEventUpdate extends ProdiEvent {
  final Prodi prodi;

  ProdiEventUpdate(this.prodi);
}

class ProdiEventDelete extends ProdiEvent {
  final String id;

  ProdiEventDelete(this.id);
}
