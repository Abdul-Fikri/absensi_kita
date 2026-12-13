

import 'package:frontend/models/jadwal_matakuliah.dart';
import 'package:frontend/page/add_jadwal_matakuliah_page.dart';
import 'package:frontend/page/detail_jadwal_matakuliah_page.dart';
import 'package:frontend/page/error.dart';
import 'package:frontend/page/home_page.dart';
import 'package:frontend/page/jadwal_matakuliah_page.dart';
import 'package:go_router/go_router.dart';

part 'route_name.dart';

// GoRouter configuration
final router = GoRouter(
  errorBuilder: (context, state) => const ErrorPage(),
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
