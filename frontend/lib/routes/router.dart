import 'package:frontend/models/absensi.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/jadwal_matakuliah.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/models/mata_kuliah.dart';
import 'package:frontend/models/prodi.dart';
import 'package:frontend/page/add_jadwal_matakuliah_page.dart';
import 'package:frontend/page/absensi_page.dart';
import 'package:frontend/page/detail_absensi_page.dart';
import 'package:frontend/page/detail_dosen_page.dart';
import 'package:frontend/page/detail_mahasiswa_page.dart';
import 'package:frontend/page/detail_jadwal_matakuliah_page.dart';
import 'package:frontend/page/detail_mata_kuliah_page.dart';
import 'package:frontend/page/detail_prodi_page.dart';
import 'package:frontend/page/error.dart';
import 'package:frontend/page/form_dosen_page.dart';
import 'package:frontend/page/form_mahasiswa_page.dart';
import 'package:frontend/page/form_absensi_page.dart';
import 'package:frontend/page/form_mata_kuliah_page.dart';
import 'package:frontend/page/form_prodi_page.dart';
import 'package:frontend/page/home_page.dart';
import 'package:frontend/page/jadwal_matakuliah_page.dart';
import 'package:frontend/page/dosen_page.dart';
import 'package:frontend/page/mata_kuliah_page.dart';
import 'package:frontend/page/mahasiswa_page.dart';
import 'package:frontend/page/prodi_page.dart';
import 'package:go_router/go_router.dart';

part 'route_name.dart';

// GoRouter configuration
final router = GoRouter(
  errorBuilder: (context, state) => const ErrorPage(),
  routes: [
    GoRoute(
      path: '/',
      name: Routes.home,
      builder: (context, state) => const HomePage(),
      routes: [
        GoRoute(
          path: 'mahasiswa',
          name: Routes.mahasiswa,
          builder: (context, state) => const MahasiswaPage(),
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
                  builder: (context, state) =>
                      FormMahasiswaPage(mahasiswa: state.extra as Mahasiswa?),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'dosen',
          name: Routes.dosen,
          builder: (context, state) => const DosenPage(),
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
                  builder: (context, state) =>
                      FormDosenPage(dosen: state.extra as Dosen?),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'mata-kuliah',
          name: Routes.mataKuliah,
          builder: (context, state) => const MataKuliahPage(),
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
                    mataKuliah: state.extra as MataKuliah?,
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'absensi',
          name: Routes.absensi,
          builder: (context, state) => const AbsensiPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.tambahAbsensi,
              builder: (context, state) => const FormAbsensiPage(),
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
                  builder: (context, state) {
                    final extra = state.extra;
                    Absensi? absensi;

                    if (extra is Absensi) {
                      absensi = extra;
                    } else if (extra is Map<String, dynamic>) {
                      absensi = Absensi.fromJson(extra);
                    }

                    return FormAbsensiPage(absensi: absensi);
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: 'prodi',
          name: Routes.prodi,
          builder: (context, state) => const ProdiPage(),
          routes: [
            GoRoute(
              path: 'tambah',
              name: Routes.tambahProdi,
              builder: (context, state) => FormProdiPage(),
            ),
            GoRoute(
              path: ':prodiId',
              name: Routes.detailProdi,
              builder: (context, state) =>
                  DetailProdiPage(prodiId: state.pathParameters['prodiId']!),
              routes: [
                GoRoute(
                  path: 'ubah',
                  name: Routes.ubahProdi,
                  builder: (context, state) =>
                      FormProdiPage(prodi: state.extra as Prodi?),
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
