
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/prodi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProdiPage extends StatefulWidget {
  const ProdiPage({super.key});

  @override
  State<ProdiPage> createState() => _ProdiPageState();
}

class _ProdiPageState extends State<ProdiPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProdiBloc>().add(ProdiEventLoadList());
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Program Studi'),
            body: Column(
              children: [
                TextButton(
                  onPressed: () => context.pushNamed(Routes.tambahProdi),
                  child: const Text('Tambah program studi'),
                ),
                Expanded(
                  child: BlocConsumer<ProdiBloc, ProdiState>(
                    listener: (context, state) {
                      if (state is ProdiStateError) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.message)),
                        );
                      }
                    },
                    builder: (context, state) {
                      if (state is ProdiStateLoading) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      }

                      if (state is ProdiStateError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(state.message),
                              TextButton(
                                onPressed: () {
                                  context.read<ProdiBloc>().add(
                                    ProdiEventLoadList(),
                                  );
                                },
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state is ProdiStateLoadedList) {
                        if (state.prodi.isEmpty) {
                          return const Center(
                            child: Text('Belum ada data program studi.'),
                          );
                        }

                        return Column(
                          children: [
                            Expanded(
                              child: ListView.separated(
                                itemCount: state.prodi.length,
                                separatorBuilder: (context, indeks) =>
                                    const Divider(),
                                itemBuilder: (context, indeks) {
                                  final prodi = state.prodi[indeks];

                                  return ListTile(
                                    title: Text(prodi.prodi),
                                    subtitle: Text(prodi.kode),
                                    onTap: () => context.pushNamed(
                                      Routes.detailProdi,
                                      pathParameters: {
                                        'prodiId': prodi.id.toString(),
                                      },
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      }

                      return const Center(
                        child: CircularProgressIndicator(),
                      );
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
