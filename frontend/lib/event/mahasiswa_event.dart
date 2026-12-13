part of '../bloc/mahasiswa_bloc.dart';

@immutable
sealed class MahasiswaEvent {
  const MahasiswaEvent();
}

final class MahasiswaEventMuatDaftar extends MahasiswaEvent {
  const MahasiswaEventMuatDaftar({this.cari = '', this.halaman = 1});

  final String cari;
  final int halaman;
}

final class MahasiswaEventMuatDetail extends MahasiswaEvent {
  const MahasiswaEventMuatDetail(this.id);

  final int id;
}

final class MahasiswaEventSimpan extends MahasiswaEvent {
  const MahasiswaEventSimpan(this.mahasiswa);

  final Mahasiswa mahasiswa;
}

final class MahasiswaEventUbah extends MahasiswaEvent {
  const MahasiswaEventUbah({required this.id, required this.mahasiswa});

  final int id;
  final Mahasiswa mahasiswa;
}

final class MahasiswaEventHapus extends MahasiswaEvent {
  const MahasiswaEventHapus(this.id);

  final int id;
}
