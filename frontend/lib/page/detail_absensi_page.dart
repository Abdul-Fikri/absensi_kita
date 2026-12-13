import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailAbsensiPage extends StatelessWidget {
  const DetailAbsensiPage({super.key, required this.absensiId});

  final String absensiId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail absensi')),
      body: BlocConsumer<AbsensiBloc, AbsensiState>(
        listener: (context, state) {
          if (state is AbsensiStateDeleted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
            context.read<AbsensiBloc>().add(
              AbsensiEventLoadList('', 1, '', '', '', '', ''),
            );
            context.goNamed(Routes.absensi);
          } else if (state is AbsensiStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is AbsensiStateLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AbsensiStateError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  TextButton(
                    onPressed: () {
                      context.read<AbsensiBloc>().add(
                        AbsensiEventLoad(absensiId),
                      );
                    },
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          if (state is AbsensiStateLoaded &&
              state.absensi.id.toString() == absensiId) {
            return ListView(
              children: [
                ListTile(
                  title: const Text('Mahasiswa'),
                  subtitle: Text(
                    state.absensi.mahasiswa?.nama ??
                        'Mahasiswa tidak ditemukan',
                  ),
                ),
                ListTile(
                  title: const Text('Dosen'),
                  subtitle: Text(
                    state.absensi.dosen?.nama ?? 'Dosen tidak ditemukan',
                  ),
                ),
                ListTile(
                  title: const Text('Mata kuliah'),
                  subtitle: Text(
                    state.absensi.mataKuliah?.namaMataKuliah ??
                        'Mata kuliah tidak ditemukan',
                  ),
                ),
                ListTile(
                  title: const Text('Tanggal'),
                  subtitle: Text(state.absensi.tanggal),
                ),
                ListTile(
                  title: const Text('Pertemuan'),
                  subtitle: Text(state.absensi.pertemuan.toString()),
                ),
                ListTile(
                  title: const Text('Status'),
                  subtitle: Text(state.absensi.status),
                ),
                ListTile(
                  title: const Text('Keterangan'),
                  subtitle: Text(state.absensi.keterangan ?? 'Tidak ada'),
                ),
                TextButton(
                  onPressed: () {
                    final blokAbsensi = context.read<AbsensiBloc>();
                    if (!blokAbsensi.dataRelasiDimuat &&
                        blokAbsensi.state is! AbsensiStateOptionsLoading) {
                      blokAbsensi.add(AbsensiEventLoadOptions());
                    }
                    context.pushNamed(
                      Routes.ubahAbsensi,
                      pathParameters: {'absensiId': absensiId},
                      extra: state.absensi,
                    );
                  },
                  child: const Text('Ubah data'),
                ),
                TextButton(
                  onPressed: () {
                    context.read<AbsensiBloc>().add(
                      AbsensiEventDelete(absensiId),
                    );
                  },
                  child: const Text('Hapus absensi'),
                ),
              ],
            );
          }

          if (state is AbsensiStateDeleted ||
              state is AbsensiStateSaved ||
              state is AbsensiStateUpdated) {
            return const SizedBox();
          }

          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
