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
            onTap: () => context.goNamed(Routes.absensi),
          ),
        ],
      ),
    );
  }
}
