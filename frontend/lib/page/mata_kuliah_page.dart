import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MataKuliahPage extends StatefulWidget {
  const MataKuliahPage({super.key});

  @override
  State<MataKuliahPage> createState() => _MataKuliahPageState();
}

class _MataKuliahPageState extends State<MataKuliahPage> {
  @override
  void initState() {
    super.initState();
    context.read<MataKuliahBloc>().add(MataKuliahEventLoadList());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Mata Kuliah'),
            body: Column(
              children: [
                TextButton(
                  onPressed: () => context.pushNamed(Routes.tambahMataKuliah),
                  child: const Text('Tambah mata kuliah'),
                ),
                Expanded(
                  child: BlocConsumer<MataKuliahBloc, MataKuliahState>(
                    listener: (context, state) {
                      if (state is MataKuliahStateError) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(state.message)));
                      }
                    },
                    builder: (context, state) {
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
                                    MataKuliahEventLoadList(),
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
                                        'mataKuliahId': mataKuliah.id
                                            .toString(),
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
