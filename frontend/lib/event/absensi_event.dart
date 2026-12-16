part of '../bloc/absensi_bloc.dart';

@immutable
sealed class AbsensiEvent {}

class AbsensiEventLoadOptions extends AbsensiEvent {}

class AbsensiEventLoadList extends AbsensiEvent {
  final int halaman;

  AbsensiEventLoadList(this.halaman);
}

class AbsensiEventLoad extends AbsensiEvent {
  final String id;

  AbsensiEventLoad(this.id);
}

class AbsensiEventSave extends AbsensiEvent {
  final Absensi absensi;

  AbsensiEventSave(this.absensi);
}

class AbsensiEventUpdate extends AbsensiEvent {
  final Absensi absensi;

  AbsensiEventUpdate(this.absensi);
}

class AbsensiEventDelete extends AbsensiEvent {
  final String id;

  AbsensiEventDelete(this.id);
}
