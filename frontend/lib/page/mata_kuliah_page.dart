import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MataKuliahPage extends StatelessWidget {
  MataKuliahPage({super.key});

  final cariController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mata Kuliah')),
      body: Column(
        children: [
          TextField(
            controller: cariController,
            decoration: InputDecoration(
              labelText: 'Cari mata kuliah',
              suffixIcon: IconButton(
                onPressed: () {
                  context.read<MataKuliahBloc>().add(
                    MataKuliahEventLoadList(cariController.text, 1),
                  );
                },
                icon: const Icon(Icons.search),
              ),
            ),
            onSubmitted: (nilai) {
              context.read<MataKuliahBloc>().add(
                MataKuliahEventLoadList(nilai, 1),
              );
            },
          ),
          TextButton(
            onPressed: () => context.pushNamed(Routes.tambahMataKuliah),
            child: const Text('Tambah mata kuliah'),
          ),
          Expanded(
            child: BlocConsumer<MataKuliahBloc, MataKuliahState>(
              listener: (context, state) {
                if (state is MataKuliahStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                if (state is MataKuliahStateInitial) {
                  context.read<MataKuliahBloc>().add(
                    MataKuliahEventLoadList(cariController.text, 1),
                  );
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is MataKuliahStateLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is MataKuliahStateError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message),
                        TextButton(
                          onPressed: () {
                            context.read<MataKuliahBloc>().add(
                              MataKuliahEventLoadList(cariController.text, 1),
                            );
                          },
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is MataKuliahStateLoadedList) {
                  if (state.mataKuliah.isEmpty) {
                    return const Center(
                      child: Text('Belum ada data mata kuliah.'),
                    );
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          itemCount: state.mataKuliah.length,
                          separatorBuilder: (context, indeks) =>
                              const Divider(),
                          itemBuilder: (context, indeks) {
                            final mataKuliah = state.mataKuliah[indeks];
                            return ListTile(
                              title: Text(mataKuliah.namaMataKuliah),
                              subtitle: Text(
                                '${mataKuliah.kodeMataKuliah} · ${mataKuliah.sks} SKS',
                              ),
                              onTap: () => context.pushNamed(
                                Routes.detailMataKuliah,
                                pathParameters: {
                                  'mataKuliahId': mataKuliah.id.toString(),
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
                            '${state.halamanSaatIni}/${state.jumlahHalaman} · ${state.jumlahData} mata kuliah',
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: state.halamanSaatIni > 1
                                    ? () {
                                        context.read<MataKuliahBloc>().add(
                                          MataKuliahEventLoadList(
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
                                        context.read<MataKuliahBloc>().add(
                                          MataKuliahEventLoadList(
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
