import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:material_ui/material_ui.dart';

class JadwalMatakuliahPage extends StatelessWidget {
  const JadwalMatakuliahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Jadwal Kuliah'),
            body: const Placeholder(),
          ),
        ),
      ],
    );
  }
}
