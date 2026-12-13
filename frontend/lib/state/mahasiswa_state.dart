part of '../bloc/mahasiswa_bloc.dart';

@immutable
sealed class MahasiswaState {
  const MahasiswaState();
}

final class MahasiswaStateAwal extends MahasiswaState {
  const MahasiswaStateAwal();
}

final class MahasiswaStateMemuat extends MahasiswaState {
  const MahasiswaStateMemuat();
}

final class MahasiswaStateDaftarTerambil extends MahasiswaState {
  const MahasiswaStateDaftarTerambil(
    this.daftar, {
    required this.halamanSaatIni,
    required this.jumlahHalaman,
    required this.jumlahData,
    required this.cari,
  });

  final List<Mahasiswa> daftar;
  final int halamanSaatIni;
  final int jumlahHalaman;
  final int jumlahData;
  final String cari;
}

final class MahasiswaStateDetailTerambil extends MahasiswaState {
  const MahasiswaStateDetailTerambil(this.mahasiswa);

  final Mahasiswa mahasiswa;
}

final class MahasiswaStateTersimpan extends MahasiswaState {
  const MahasiswaStateTersimpan(this.pesan);

  final String pesan;
}

final class MahasiswaStateDiubah extends MahasiswaState {
  const MahasiswaStateDiubah(this.pesan, this.id);

  final String pesan;
  final int id;
}

final class MahasiswaStateTerhapus extends MahasiswaState {
  const MahasiswaStateTerhapus(this.pesan);

  final String pesan;
}

final class MahasiswaStateGagal extends MahasiswaState {
  const MahasiswaStateGagal(this.pesan);

  final String pesan;
}
