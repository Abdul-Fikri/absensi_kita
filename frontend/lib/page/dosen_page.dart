import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DosenPage extends StatelessWidget {
  DosenPage({super.key});

  final cariController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dosen')),
      body: Column(
        children: [
          TextField(
            controller: cariController,
            decoration: InputDecoration(
              labelText: 'Cari dosen',
              suffixIcon: IconButton(
                onPressed: () {
                  context.read<DosenBloc>().add(
                    DosenEventLoadList(cariController.text, 1),
                  );
                },
                icon: const Icon(Icons.search),
              ),
            ),
            onSubmitted: (nilai) {
              context.read<DosenBloc>().add(DosenEventLoadList(nilai, 1));
            },
          ),
          TextButton(
            onPressed: () => context.pushNamed(Routes.tambahDosen),
            child: const Text('Tambah dosen'),
          ),
          Expanded(
            child: BlocConsumer<DosenBloc, DosenState>(
              listener: (context, state) {
                if (state is DosenStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                if (state is DosenStateInitial) {
                  context.read<DosenBloc>().add(
                    DosenEventLoadList(cariController.text, 1),
                  );
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is DosenStateLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is DosenStateError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(state.message),
                        TextButton(
                          onPressed: () {
                            context.read<DosenBloc>().add(
                              DosenEventLoadList(cariController.text, 1),
                            );
                          },
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is DosenStateLoadedList) {
                  if (state.dosen.isEmpty) {
                    return const Center(child: Text('Belum ada data dosen.'));
                  }

                  return Column(
                    children: [
                      Expanded(
                        child: ListView.separated(
                          itemCount: state.dosen.length,
                          separatorBuilder: (context, indeks) =>
                              const Divider(),
                          itemBuilder: (context, indeks) {
                            final dosen = state.dosen[indeks];
                            return ListTile(
                              title: Text(dosen.nama),
                              subtitle: Text(dosen.nidn ?? 'NIDN tidak diisi'),
                              onTap: () => context.pushNamed(
                                Routes.detailDosen,
                                pathParameters: {
                                  'dosenId': dosen.id.toString(),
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
                            '${state.halamanSaatIni}/${state.jumlahHalaman} · ${state.jumlahData} dosen',
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: state.halamanSaatIni > 1
                                    ? () {
                                        context.read<DosenBloc>().add(
                                          DosenEventLoadList(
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
                                        context.read<DosenBloc>().add(
                                          DosenEventLoadList(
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
