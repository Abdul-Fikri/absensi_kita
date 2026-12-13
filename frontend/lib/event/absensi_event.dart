part of '../bloc/absensi_bloc.dart';

@immutable
sealed class AbsensiEvent {}

class AbsensiEventLoadOptions extends AbsensiEvent {}

class AbsensiEventLoadList extends AbsensiEvent {
  final String cari;
  final int halaman;
  final String tanggal;
  final String mahasiswaId;
  final String dosenId;
  final String mataKuliahId;
  final String status;

  AbsensiEventLoadList(
    this.cari,
    this.halaman,
    this.tanggal,
    this.mahasiswaId,
    this.dosenId,
    this.mataKuliahId,
    this.status,
  );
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
