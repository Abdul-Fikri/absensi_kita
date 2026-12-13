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
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.school_outlined),
              title: const Text('Data mahasiswa'),
              subtitle: const Text('Lihat dan kelola data mahasiswa'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed(Routes.mahasiswa),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Jadwal mata kuliah'),
              subtitle: const Text('Lihat jadwal perkuliahan'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.goNamed(Routes.jadwalMatakuliah),
            ),
          ),
        ],
      ),
    );
  }
}
