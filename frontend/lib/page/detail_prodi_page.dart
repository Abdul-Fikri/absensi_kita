import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/prodi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailProdiPage extends StatefulWidget {
  const DetailProdiPage({super.key, required this.prodiId});

  final String prodiId;

  @override
  State<DetailProdiPage> createState() => _DetailProdiPageState();
}

class _DetailProdiPageState extends State<DetailProdiPage> {
  @override
  void initState() {
    super.initState();
    context.read<ProdiBloc>().add(
      ProdiEventLoad(widget.prodiId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blokProdi = context.read<ProdiBloc>();

    return PopScope<void>(
      onPopInvokedWithResult: (didPop, hasil) {
        if (didPop) {
          blokProdi.add(ProdiEventLoadList());
        }
      },
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Scaffold(
              appBar: const Header(title: 'Detail program studi'),
              body: BlocConsumer<ProdiBloc, ProdiState>(
                listener: (context, state) {
                  if (state is ProdiStateDeleted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(state.message)),
                    );

                    context.read<ProdiBloc>().add(
                      ProdiEventLoadList(),
                    );

                    context.goNamed(Routes.prodi);
                  } else if (state is ProdiStateError) {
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
                                ProdiEventLoad(widget.prodiId),
                              );
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is ProdiStateLoaded &&
                      state.prodi.id.toString() == widget.prodiId) {
                    return ListView(
                      children: [
                        ListTile(
                          title: const Text('Kode program studi'),
                          subtitle: Text(state.prodi.kode),
                        ),
                        ListTile(
                          title: const Text('Nama program studi'),
                          subtitle: Text(state.prodi.prodi),
                        ),
                        TextButton(
                          onPressed: () {
                            context.pushNamed(
                              Routes.ubahProdi,
                              pathParameters: {
                                'prodiId': widget.prodiId,
                              },
                              extra: state.prodi,
                            );
                          },
                          child: const Text('Ubah data'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<ProdiBloc>().add(
                              ProdiEventDelete(widget.prodiId),
                            );
                          },
                          child: const Text('Hapus program studi'),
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
          ),
        ],
      ),
    );
  }
}
