import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailDosenPage extends StatefulWidget {
  const DetailDosenPage({super.key, required this.dosenId});

  final String dosenId;

  @override
  State<DetailDosenPage> createState() => _DetailDosenPageState();
}

class _DetailDosenPageState extends State<DetailDosenPage> {
  @override
  void initState() {
    super.initState();
    context.read<DosenBloc>().add(DosenEventLoad(widget.dosenId));
  }

  @override
  Widget build(BuildContext context) {
    final blokDosen = context.read<DosenBloc>();
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, hasil) {
        if (didPop) {
          blokDosen.add(DosenEventLoadList());
        }
      },
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Scaffold(
              appBar: const Header(title: 'Detail dosen'),
              body: BlocConsumer<DosenBloc, DosenState>(
                listener: (context, state) {
                  if (state is DosenStateDeleted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(state.message)));
                    context.read<DosenBloc>().add(DosenEventLoadList());
                    context.goNamed(Routes.dosen);
                  } else if (state is DosenStateError) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(state.message)));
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
                                DosenEventLoad(widget.dosenId),
                              );
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is DosenStateLoaded &&
                      state.dosen.id.toString() == widget.dosenId) {
                    return ListView(
                      children: [
                        ListTile(
                          title: const Text('Nama'),
                          subtitle: Text(state.dosen.nama),
                        ),
                        ListTile(
                          title: const Text('NIDN'),
                          subtitle: Text(state.dosen.nidn ?? 'Tidak diisi'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.pushNamed(
                              Routes.ubahDosen,
                              pathParameters: {'dosenId': widget.dosenId},
                              extra: state.dosen,
                            );
                          },
                          child: const Text('Ubah data'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<DosenBloc>().add(
                              DosenEventDelete(widget.dosenId),
                            );
                          },
                          child: const Text('Hapus dosen'),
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
