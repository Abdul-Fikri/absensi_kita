part of '../bloc/jadwal_matakuliah_bloc.dart';


@immutable
sealed class JadwalMatakuliahEvent {}

class JadwalMatakuliahEventLoadList extends JadwalMatakuliahEvent {}

class JadwalMatakuliahEventLoad extends JadwalMatakuliahEvent {
  final String id;

  JadwalMatakuliahEventLoad(this.id);
}

class JadwalMatakuliahEventSave extends JadwalMatakuliahEvent {
  final JadwalMatakuliah jadwalMatakuliah;

  JadwalMatakuliahEventSave(this.jadwalMatakuliah);
}

class JadwalMatakuliahEventUpdate extends JadwalMatakuliahEvent {
  final JadwalMatakuliah jadwalMatakuliah;

  JadwalMatakuliahEventUpdate(this.jadwalMatakuliah);
}

class JadwalMatakuliahEventDelete extends JadwalMatakuliahEvent {
  final String id;

  JadwalMatakuliahEventDelete(this.id);
}
