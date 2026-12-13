part of '../bloc/mahasiswa_bloc.dart';

@immutable
sealed class MahasiswaEvent {}

class MahasiswaEventLoadList extends MahasiswaEvent {
  final String cari;
  final int halaman;

  MahasiswaEventLoadList(this.cari, this.halaman);
}

class MahasiswaEventLoad extends MahasiswaEvent {
  final String id;

  MahasiswaEventLoad(this.id);
}

class MahasiswaEventSave extends MahasiswaEvent {
  final Mahasiswa mahasiswa;

  MahasiswaEventSave(this.mahasiswa);
}

class MahasiswaEventUpdate extends MahasiswaEvent {
  final Mahasiswa mahasiswa;

  MahasiswaEventUpdate(this.mahasiswa);
}

class MahasiswaEventDelete extends MahasiswaEvent {
  final String id;

  MahasiswaEventDelete(this.id);
}
