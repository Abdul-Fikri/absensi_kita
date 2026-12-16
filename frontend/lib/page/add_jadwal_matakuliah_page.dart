import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/jadwal_matakuliah_bloc.dart';
import 'package:frontend/models/jadwal_matakuliah.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';

import 'package:go_router/go_router.dart';

class AddJadwalMatakuliahPage extends StatelessWidget {
  AddJadwalMatakuliahPage({super.key});

  final kodeMatkulController = TextEditingController();
  final namaMatkulController = TextEditingController();
  final dosenController = TextEditingController();
  final hariController = TextEditingController();
  final jamMulaiController = TextEditingController();
  final jamSelesaiController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Tambah Jadwal Kuliah'),
            body: Column(
              children: [
                Text('Add Jadwal Matakuliah Page'),
                TextField(
                  controller: kodeMatkulController,
                  decoration: InputDecoration(labelText: 'Kode Matkul'),
                ),
                TextField(
                  controller: namaMatkulController,
                  decoration: InputDecoration(labelText: 'Nama Matkul'),
                ),
                TextField(
                  controller: dosenController,
                  decoration: InputDecoration(labelText: 'Dosen'),
                ),
                TextField(
                  controller: hariController,
                  decoration: InputDecoration(labelText: 'Hari'),
                ),
                TextField(
                  controller: jamMulaiController,
                  decoration: InputDecoration(labelText: 'Jam Mulai'),
                ),
                TextField(
                  controller: jamSelesaiController,
                  decoration: InputDecoration(labelText: 'Jam Selesai'),
                ),
                BlocConsumer<JadwalMatakuliahBloc, JadwalMatakuliahState>(
                  listener: (context, state) {
                    if (state is JadwalMatakuliahStateSaved) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(state.message)));
                      context.go("/");
                    } else if (state is JadwalMatakuliahStateError) {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(state.message)));
                    }
                  },
                  builder: (context, state) {
                    return TextButton.icon(
                      label: state is JadwalMatakuliahStateLoading
                          ? Text('Saving...')
                          : Text('Save'),
                      icon: Icon(Icons.save),
                      onPressed: () {
                        final kodeMatkul = kodeMatkulController.text;
                        final namaMatkul = namaMatkulController.text;
                        final dosen = dosenController.text;
                        final hari = hariController.text;
                        final jamMulai = jamMulaiController.text;
                        final jamSelesai = jamSelesaiController.text;
                        context.read<JadwalMatakuliahBloc>().add(
                          JadwalMatakuliahEventSave(
                            JadwalMatakuliah(
                              id: '',
                              kodeMatkul: kodeMatkul,
                              namaMatkul: namaMatkul,
                              dosen: dosen,
                              hari: hari,
                              jamMulai: int.tryParse(jamMulai),
                              jamSelesai: int.tryParse(jamSelesai),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
