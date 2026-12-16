import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final path = GoRouterState.of(context).uri.path;

    return SizedBox(
      width: wide ? 248 : 72,
      child: Material(
        color: const Color.fromARGB(122, 65, 2, 138),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(wide ? 20 : 12),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(121, 35, 5, 63),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.fact_check_rounded,
                        color: Colors.white,
                      ),
                    ),
                    if (wide) ...[
                      const SizedBox(width: 12),
                      const Text(
                        'Absensi Kita',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListTileTheme(
                  selectedTileColor: const Color.fromARGB(121, 35, 5, 63),
                  selectedColor: const Color(0xFFDCE4F7),
                  iconColor: const Color(0xFFDCE4F7),
                  textColor: const Color(0xFFDCE4F7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: wide ? 12 : 4),
                    children: [
                      ListTile(
                        leading: const Icon(Icons.home_outlined),
                        title: wide ? const Text('Home') : null,
                        selected: path == '/' ,
                        onTap: () => context.go('/'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.school_outlined),
                        title: wide ? const Text('Mahasiswa') : null,
                        selected: path.startsWith('/mahasiswa'),
                        onTap: () => context.go('/mahasiswa'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: wide ? const Text('Dosen') : null,
                        selected: path.startsWith('/dosen'),
                        onTap: () => context.go('/dosen'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.menu_book_outlined),
                        title: wide ? const Text('Mata Kuliah') : null,
                        selected: path.startsWith('/mata-kuliah'),
                        onTap: () => context.go('/mata-kuliah'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.fact_check_outlined),
                        title: wide ? const Text('Absensi') : null,
                        selected: path.startsWith('/absensi'),
                        onTap: () => context.go('/absensi'),
                      ),
                      ListTile(
                        leading: const Icon(Icons.book_outlined),
                        title: wide ? const Text('Prodi') : null,
                        selected: path.startsWith('/prodi'),
                        onTap: () => context.go('/prodi'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
