import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MahasiswaPage extends StatelessWidget {
  MahasiswaPage({super.key});

  final cariController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mahasiswa')),
      body: Column(
        children: [
          TextField(
            controller: cariController,
            decoration: InputDecoration(
              labelText: 'Cari mahasiswa',
              suffixIcon: IconButton(
                onPressed: () {
                  context.read<MahasiswaBloc>().add(
                    MahasiswaEventLoadList(cariController.text, 1),
                  );
                },
                icon: const Icon(Icons.search),
              ),
            ),
            onSubmitted: (nilai) {
              context.read<MahasiswaBloc>().add(
                MahasiswaEventLoadList(nilai, 1),
              );
            },
          ),
          TextButton(
            onPressed: () => context.pushNamed(Routes.tambahMahasiswa),
            child: const Text('Tambah mahasiswa'),
          ),
          Expanded(
            child: BlocConsumer<MahasiswaBloc, MahasiswaState>(
              listener: (context, state) {
                if (state is MahasiswaStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                if (state is MahasiswaStateInitial) {
                  context.read<MahasiswaBloc>().add(
                    MahasiswaEventLoadList(cariController.text, 1),
                  );
                  return const Center(child: CircularProgressIndicator());
                }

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
                              MahasiswaEventLoadList(cariController.text, 1),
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
                                '${mahasiswa.nim} - ${mahasiswa.programStudi} - ${mahasiswa.angkatan}',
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${state.halamanSaatIni}/${state.jumlahHalaman} · ${state.jumlahData} mahasiswa',
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: state.halamanSaatIni > 1
                                    ? () {
                                        context.read<MahasiswaBloc>().add(
                                          MahasiswaEventLoadList(
                                            cariController.text,
                                            state.halamanSaatIni - 1,
                                          ),
                                        );
                                      }
                                    : null,
                                icon: const Icon(Icons.chevron_left),
                              ),
                              IconButton(
                                onPressed:
                                    state.halamanSaatIni < state.jumlahHalaman
                                    ? () {
                                        context.read<MahasiswaBloc>().add(
                                          MahasiswaEventLoadList(
                                            cariController.text,
                                            state.halamanSaatIni + 1,
                                          ),
                                        );
                                      }
                                    : null,
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
