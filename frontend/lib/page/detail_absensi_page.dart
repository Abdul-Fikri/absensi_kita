import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailAbsensiPage extends StatefulWidget {
  const DetailAbsensiPage({super.key, required this.absensiId});

  final String absensiId;

  @override
  State<DetailAbsensiPage> createState() => _DetailAbsensiPageState();
}

class _DetailAbsensiPageState extends State<DetailAbsensiPage> {
  @override
  void initState() {
    super.initState();
    context.read<AbsensiBloc>().add(AbsensiEventLoad(widget.absensiId));
  }

  @override
  Widget build(BuildContext context) {
    final blokAbsensi = context.read<AbsensiBloc>();
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, hasil) {
        if (didPop) {
          blokAbsensi.add(AbsensiEventLoadList());
        }
      },
      child: Row(
        children: [
          const Sidebar(),
          Expanded(
            child: Scaffold(
              appBar: const Header(title: 'Detail absensi'),
              body: BlocConsumer<AbsensiBloc, AbsensiState>(
                listener: (context, state) {
                  if (state is AbsensiStateDeleted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(state.message)));
                    context.read<AbsensiBloc>().add(AbsensiEventLoadList());
                    context.goNamed(Routes.absensi);
                  } else if (state is AbsensiStateError) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(state.message)));
                  }
                },
                builder: (context, state) {
                  if (state is AbsensiStateLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state is AbsensiStateError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message),
                          TextButton(
                            onPressed: () {
                              context.read<AbsensiBloc>().add(
                                AbsensiEventLoad(widget.absensiId),
                              );
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (state is AbsensiStateLoaded &&
                      state.absensi.id.toString() == widget.absensiId) {
                    return ListView(
                      children: [
                        ListTile(
                          title: const Text('Mahasiswa'),
                          subtitle: Text(
                            state.absensi.mahasiswa?.nama ??
                                'Mahasiswa tidak ditemukan',
                          ),
                        ),
                        ListTile(
                          title: const Text('Dosen'),
                          subtitle: Text(
                            state.absensi.dosen?.nama ??
                                'Dosen tidak ditemukan',
                          ),
                        ),
                        ListTile(
                          title: const Text('Mata kuliah'),
                          subtitle: Text(
                            state.absensi.mataKuliah?.namaMataKuliah ??
                                'Mata kuliah tidak ditemukan',
                          ),
                        ),
                        ListTile(
                          title: const Text('Tanggal'),
                          subtitle: Text(state.absensi.tanggal),
                        ),
                        ListTile(
                          title: const Text('Pertemuan'),
                          subtitle: Text(state.absensi.pertemuan.toString()),
                        ),
                        ListTile(
                          title: const Text('Status'),
                          subtitle: Text(state.absensi.status),
                        ),
                        ListTile(
                          title: const Text('Keterangan'),
                          subtitle: Text(
                            state.absensi.keterangan ?? 'Tidak ada',
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            context.pushNamed(
                              Routes.ubahAbsensi,
                              pathParameters: {'absensiId': widget.absensiId},
                              extra: state.absensi,
                            );
                          },
                          child: const Text('Ubah data'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<AbsensiBloc>().add(
                              AbsensiEventDelete(widget.absensiId),
                            );
                          },
                          child: const Text('Hapus absensi'),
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
