import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailMataKuliahPage extends StatefulWidget {
  const DetailMataKuliahPage({super.key, required this.mataKuliahId});

  final String mataKuliahId;

  @override
  State<DetailMataKuliahPage> createState() => _DetailMataKuliahPageState();
}

class _DetailMataKuliahPageState extends State<DetailMataKuliahPage> {
  @override
  void initState() {
    super.initState();
    context.read<MataKuliahBloc>().add(
      MataKuliahEventLoad(widget.mataKuliahId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blokMataKuliah = context.read<MataKuliahBloc>();
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, hasil) {
        if (didPop) {
          blokMataKuliah.add(MataKuliahEventLoadList());
        }
      },
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Scaffold(
              appBar: const Header(title: 'Detail mata kuliah'),
              body: BlocConsumer<MataKuliahBloc, MataKuliahState>(
                listener: (context, state) {
                  if (state is MataKuliahStateDeleted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(state.message)));
                    context.read<MataKuliahBloc>().add(
                      MataKuliahEventLoadList(),
                    );
                    context.goNamed(Routes.mataKuliah);
                  } else if (state is MataKuliahStateError) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(state.message)));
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
                                MataKuliahEventLoad(widget.mataKuliahId),
                              );
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is MataKuliahStateLoaded &&
                      state.mataKuliah.id.toString() == widget.mataKuliahId) {
                    return ListView(
                      children: [
                        ListTile(
                          title: const Text('Kode mata kuliah'),
                          subtitle: Text(state.mataKuliah.kodeMataKuliah),
                        ),
                        ListTile(
                          title: const Text('Nama mata kuliah'),
                          subtitle: Text(state.mataKuliah.namaMataKuliah),
                        ),
                        ListTile(
                          title: const Text('SKS'),
                          subtitle: Text(state.mataKuliah.sks.toString()),
                        ),
                        TextButton(
                          onPressed: () {
                            context.pushNamed(
                              Routes.ubahMataKuliah,
                              pathParameters: {
                                'mataKuliahId': widget.mataKuliahId,
                              },
                              extra: state.mataKuliah,
                            );
                          },
                          child: const Text('Ubah data'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<MataKuliahBloc>().add(
                              MataKuliahEventDelete(widget.mataKuliahId),
                            );
                          },
                          child: const Text('Hapus mata kuliah'),
                        ),
                      ],
                    );
                  }

                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
