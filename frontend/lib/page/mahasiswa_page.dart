import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  @override
  void initState() {
    super.initState();
    context.read<MahasiswaBloc>().add(MahasiswaEventLoadList());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Mahasiswa'),
            body: Column(
              children: [
                TextButton(
                  onPressed: () => context.pushNamed(Routes.tambahMahasiswa),
                  child: const Text('Tambah mahasiswa'),
                ),
                Expanded(
                  child: BlocConsumer<MahasiswaBloc, MahasiswaState>(
                    listener: (context, state) {
                      if (state is MahasiswaStateError) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(state.message)));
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
                                    MahasiswaEventLoadList(),
                                  );
                                },
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state is MahasiswaStateLoadedList) {
                        if (state.mahasiswa.isEmpty) {
                          return const Center(
                            child: Text('Belum ada data mahasiswa.'),
                          );
                        }

                        return Column(
                          children: [
                            Expanded(
                              child: ListView.separated(
                                itemCount: state.mahasiswa.length,
                                separatorBuilder: (context, indeks) =>
                                    const Divider(),
                                itemBuilder: (context, indeks) {
                                  final mahasiswa = state.mahasiswa[indeks];
                                  return ListTile(
                                    title: Text(mahasiswa.nama),
                                    subtitle: Text(
                                      '${mahasiswa.nim} - ${mahasiswa.prodi?.prodi ?? '-'} - ${mahasiswa.angkatan}',
                                    ),
                                    onTap: () => context.pushNamed(
                                      Routes.detailMahasiswa,
                                      pathParameters: {
                                        'mahasiswaId': mahasiswa.id.toString(),
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      }

                      return const Center(child: CircularProgressIndicator());
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
