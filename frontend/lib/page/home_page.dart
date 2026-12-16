import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Dashboard'),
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
                  ListTile(
                  title: const Text('Data prodi'),
                  onTap: () => context.goNamed(Routes.prodi),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
