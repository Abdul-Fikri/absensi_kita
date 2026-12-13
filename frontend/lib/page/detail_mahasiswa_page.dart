import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailMahasiswaPage extends StatelessWidget {
  const DetailMahasiswaPage({super.key, required this.mahasiswaId});

  final String mahasiswaId;

  @override
  Widget build(BuildContext context) {
    final blokMahasiswa = context.read<MahasiswaBloc>();
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, hasil) {
        if (didPop) {
          blokMahasiswa.add(MahasiswaEventLoadList('', 1));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Detail mahasiswa')),
        body: BlocConsumer<MahasiswaBloc, MahasiswaState>(
          listener: (context, state) {
            if (state is MahasiswaStateDeleted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
              context.goNamed(Routes.mahasiswa);
            } else if (state is MahasiswaStateError) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is MahasiswaStateLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MahasiswaStateError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    TextButton(
                      onPressed: () {
                        context.read<MahasiswaBloc>().add(
                          MahasiswaEventLoad(mahasiswaId),
                        );
                      },
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }

            if (state is MahasiswaStateLoaded &&
                state.mahasiswa.id.toString() == mahasiswaId) {
              return ListView(
                children: [
                  ListTile(
                    title: const Text('Nama'),
                    subtitle: Text(state.mahasiswa.nama),
                  ),
                  ListTile(
                    title: const Text('NIM'),
                    subtitle: Text(state.mahasiswa.nim),
                  ),
                  ListTile(
                    title: const Text('Program studi'),
                    subtitle: Text(state.mahasiswa.programStudi),
                  ),
                  ListTile(
                    title: const Text('Angkatan'),
                    subtitle: Text(state.mahasiswa.angkatan.toString()),
                  ),
                  TextButton(
                    onPressed: () {
                      context.pushNamed(
                        Routes.ubahMahasiswa,
                        pathParameters: {'mahasiswaId': mahasiswaId},
                        extra: state.mahasiswa,
                      );
                    },
                    child: const Text('Ubah data'),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<MahasiswaBloc>().add(
                        MahasiswaEventDelete(mahasiswaId),
                      );
                    },
                    child: const Text('Hapus mahasiswa'),
                  ),
                ],
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
