import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/models/absensi.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/jadwal_matakuliah.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/models/mata_kuliah.dart';
import 'package:frontend/page/add_jadwal_matakuliah_page.dart';
import 'package:frontend/page/absensi_page.dart';
import 'package:frontend/page/detail_absensi_page.dart';
import 'package:frontend/page/detail_dosen_page.dart';
import 'package:frontend/page/detail_mahasiswa_page.dart';
import 'package:frontend/page/detail_jadwal_matakuliah_page.dart';
import 'package:frontend/page/detail_mata_kuliah_page.dart';
import 'package:frontend/page/error.dart';
import 'package:frontend/page/form_dosen_page.dart';
import 'package:frontend/page/form_mahasiswa_page.dart';
import 'package:frontend/page/form_absensi_page.dart';
import 'package:frontend/page/form_mata_kuliah_page.dart';
import 'package:frontend/page/home_page.dart';
import 'package:frontend/page/jadwal_matakuliah_page.dart';
import 'package:frontend/page/dosen_page.dart';
import 'package:frontend/page/mata_kuliah_page.dart';
import 'package:frontend/page/mahasiswa_page.dart';
import 'package:go_router/go_router.dart';

part 'route_name.dart';

// GoRouter configuration
final router = GoRouter(
  errorBuilder: (context, state) => const ErrorPage(),
  onEnter: (context, currentState, nextState, goRouter) {
    final bagianJalur = nextState.uri.pathSegments;
    final jalurSebelumnya = currentState.uri.pathSegments;
    if (bagianJalur.isEmpty) {
      return const Allow();
    }

    if (bagianJalur.first == 'mahasiswa') {
      final blokMahasiswa = context.read<MahasiswaBloc>();
      final dariDetail =
          jalurSebelumnya.length > 1 &&
          jalurSebelumnya.first == 'mahasiswa' &&
          jalurSebelumnya[1] != 'tambah';
      if (bagianJalur.length == 1 && !dariDetail) {
        blokMahasiswa.add(MahasiswaEventLoadList('', 1));
      } else if (bagianJalur.length == 2 && bagianJalur[1] != 'tambah') {
        blokMahasiswa.add(MahasiswaEventLoad(bagianJalur[1]));
      }
    } else if (bagianJalur.first == 'dosen') {
      final blokDosen = context.read<DosenBloc>();
      final dariDetail =
          jalurSebelumnya.length > 1 &&
          jalurSebelumnya.first == 'dosen' &&
          jalurSebelumnya[1] != 'tambah';
      if (bagianJalur.length == 1 && !dariDetail) {
        blokDosen.add(DosenEventLoadList('', 1));
      } else if (bagianJalur.length == 2 && bagianJalur[1] != 'tambah') {
        blokDosen.add(DosenEventLoad(bagianJalur[1]));
      }
    } else if (bagianJalur.first == 'mata-kuliah') {
      final blokMataKuliah = context.read<MataKuliahBloc>();
      final dariDetail =
          jalurSebelumnya.length > 1 &&
          jalurSebelumnya.first == 'mata-kuliah' &&
          jalurSebelumnya[1] != 'tambah';
      if (bagianJalur.length == 1 && !dariDetail) {
        blokMataKuliah.add(MataKuliahEventLoadList('', 1));
      } else if (bagianJalur.length == 2 && bagianJalur[1] != 'tambah') {
        blokMataKuliah.add(MataKuliahEventLoad(bagianJalur[1]));
      }
    } else if (bagianJalur.first == 'absensi') {
      final blokAbsensi = context.read<AbsensiBloc>();
      final dariDetail =
          jalurSebelumnya.length > 1 &&
          jalurSebelumnya.first == 'absensi' &&
          jalurSebelumnya[1] != 'tambah';
      if (bagianJalur.length == 1 && !dariDetail) {
        if (blokAbsensi.dataRelasiDimuat) {
          blokAbsensi.add(AbsensiEventLoadList('', 1, '', '', '', '', ''));
        } else if (blokAbsensi.state is! AbsensiStateOptionsLoading) {
          blokAbsensi.add(AbsensiEventLoadOptions());
        }
      } else if (bagianJalur.length == 2 && bagianJalur[1] != 'tambah') {
        blokAbsensi.add(AbsensiEventLoad(bagianJalur[1]));
      } else if ((bagianJalur.length == 2 && bagianJalur[1] == 'tambah') ||
          (bagianJalur.length == 3 && bagianJalur[2] == 'ubah')) {
        if (!blokAbsensi.dataRelasiDimuat &&
            blokAbsensi.state is! AbsensiStateOptionsLoading) {
          blokAbsensi.add(AbsensiEventLoadOptions());
        }
      }
    }

    return const Allow();
  },
  routes: [
    // KALAU 1 LEVEL -> Push Replacement
    // KALAU SUB LEVEL -> Push (biasa)
    // Prioritas dalam pebuatan GoRoute (Urutan dari atas -> bawah)
    GoRoute(
      path: '/',
      name: Routes.home,
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'mahasiswa',
          name: Routes.mahasiswa,
          builder: (context, state) => MahasiswaPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.tambahMahasiswa,
              builder: (context, state) => FormMahasiswaPage(),
            ),
            GoRoute(
              path: ':mahasiswaId',
              name: Routes.detailMahasiswa,
              builder: (context, state) => DetailMahasiswaPage(
                mahasiswaId: state.pathParameters['mahasiswaId']!,
              ),
              routes: [
                GoRoute(
                  path: 'ubah',
                  name: Routes.ubahMahasiswa,
                  builder: (context, state) => FormMahasiswaPage(
                    mahasiswa: _modelDariExtra(
                      state.extra,
                      state.pathParameters['mahasiswaId']!,
                      Mahasiswa.fromJson,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'dosen',
          name: Routes.dosen,
          builder: (context, state) => DosenPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.tambahDosen,
              builder: (context, state) => FormDosenPage(),
            ),
            GoRoute(
              path: ':dosenId',
              name: Routes.detailDosen,
              builder: (context, state) =>
                  DetailDosenPage(dosenId: state.pathParameters['dosenId']!),
              routes: [
                GoRoute(
                  path: 'ubah',
                  name: Routes.ubahDosen,
                  builder: (context, state) => FormDosenPage(
                    dosen: _modelDariExtra(
                      state.extra,
                      state.pathParameters['dosenId']!,
                      Dosen.fromJson,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'mata-kuliah',
          name: Routes.mataKuliah,
          builder: (context, state) => MataKuliahPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.tambahMataKuliah,
              builder: (context, state) => FormMataKuliahPage(),
            ),
            GoRoute(
              path: ':mataKuliahId',
              name: Routes.detailMataKuliah,
              builder: (context, state) => DetailMataKuliahPage(
                mataKuliahId: state.pathParameters['mataKuliahId']!,
              ),
              routes: [
                GoRoute(
                  path: 'ubah',
                  name: Routes.ubahMataKuliah,
                  builder: (context, state) => FormMataKuliahPage(
                    mataKuliah: _modelDariExtra(
                      state.extra,
                      state.pathParameters['mataKuliahId']!,
                      MataKuliah.fromJson,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'absensi',
          name: Routes.absensi,
          builder: (context, state) => AbsensiPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.tambahAbsensi,
              builder: (context, state) => FormAbsensiPage(),
            ),
            GoRoute(
              path: ':absensiId',
              name: Routes.detailAbsensi,
              builder: (context, state) => DetailAbsensiPage(
                absensiId: state.pathParameters['absensiId']!,
              ),
              routes: [
                GoRoute(
                  path: 'ubah',
                  name: Routes.ubahAbsensi,
                  builder: (context, state) => FormAbsensiPage(
                    absensi: _modelDariExtra(
                      state.extra,
                      state.pathParameters['absensiId']!,
                      Absensi.fromJson,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'jadwal-matakuliah',
          name: Routes.jadwalMatakuliah,
          builder: (context, state) => const JadwalMatakuliahPage(),
          routes: [
            GoRoute(
              path: ':jadwalId',
              name: Routes.detailJadwalMatakuliah,
              builder: (context, state) => DetailJadwalMatakuliahPage(
                jadwalId: state.pathParameters['jadwalId'].toString(),
                jadwalMatakuliah: state.extra as JadwalMatakuliah,
              ),
            ),
          ],
        ),
        GoRoute(
          path: 'add-jadwal-matakuliah',
          name: Routes.addJadwalMatakuliah,
          builder: (context, state) => AddJadwalMatakuliahPage(),
        ),
      ],
    ),
  ],
);

T? _modelDariExtra<T>(
  Object? extra,
  String id,
  T Function(Map<String, dynamic>) dariJson,
) {
  if (extra is T) {
    return extra;
  }
  if (extra is Map<String, dynamic>) {
    final data = Map<String, dynamic>.from(extra);
    data['id'] ??= int.tryParse(id);
    return dariJson(data);
  }
  return null;
}
