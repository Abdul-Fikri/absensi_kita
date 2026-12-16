import 'package:frontend/models/jadwal_matakuliah.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:material_ui/material_ui.dart';

class DetailJadwalMatakuliahPage extends StatelessWidget {
  const DetailJadwalMatakuliahPage({
    super.key,
    required this.jadwalId,
    required this.jadwalMatakuliah,
  });

  final String jadwalId;
  final JadwalMatakuliah jadwalMatakuliah;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Detail Jadwal Kuliah'),
            body: const Placeholder(),
          ),
        ),
      ],
    );
  }
}
