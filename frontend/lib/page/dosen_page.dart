import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DosenPage extends StatefulWidget {
  const DosenPage({super.key});

  @override
  State<DosenPage> createState() => _DosenPageState();
}

class _DosenPageState extends State<DosenPage> {
  @override
  void initState() {
    super.initState();
    context.read<DosenBloc>().add(DosenEventLoadList());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Dosen'),
            body: Column(
              children: [
                TextButton(
                  onPressed: () => context.pushNamed(Routes.tambahDosen),
                  child: const Text('Tambah dosen'),
                ),
                Expanded(
                  child: BlocConsumer<DosenBloc, DosenState>(
                    listener: (context, state) {
                      if (state is DosenStateError) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(state.message)));
                      }
                    },
                    builder: (context, state) {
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
                                    DosenEventLoadList(),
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
                          return const Center(
                            child: Text('Belum ada data dosen.'),
                          );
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
                                    subtitle: Text(
                                      dosen.nidn ?? 'NIDN tidak diisi',
                                    ),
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
