import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Absensi Mahasiswa')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Data mahasiswa'),
            onTap: () => context.goNamed(Routes.mahasiswa),
          ),
          ListTile(
            title: const Text('Data dosen'),
            onTap: () => context.goNamed(Routes.dosen),
          ),
          ListTile(
            title: const Text('Data mata kuliah'),
            onTap: () => context.goNamed(Routes.mataKuliah),
          ),
          ListTile(
            title: const Text('Data absensi'),
            onTap: () {
              final blokAbsensi = context.read<AbsensiBloc>();
              if (blokAbsensi.dataRelasiDimuat) {
                blokAbsensi.add(
                  AbsensiEventLoadList('', 1, '', '', '', '', ''),
                );
              } else if (blokAbsensi.state is! AbsensiStateOptionsLoading) {
                blokAbsensi.add(AbsensiEventLoadOptions());
              }
              context.goNamed(Routes.absensi);
            },
          ),
        ],
      ),
    );
  }
}
