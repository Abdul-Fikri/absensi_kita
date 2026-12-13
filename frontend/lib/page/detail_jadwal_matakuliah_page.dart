import 'package:flutter/widgets.dart';
import 'package:frontend/models/jadwal_matakuliah.dart';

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
    return const Placeholder();
  }
}
