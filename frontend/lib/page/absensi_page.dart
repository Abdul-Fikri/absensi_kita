import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AbsensiPage extends StatefulWidget {
  const AbsensiPage({super.key});

  @override
  State<AbsensiPage> createState() => _AbsensiPageState();
}

class _AbsensiPageState extends State<AbsensiPage> {
  @override
  void initState() {
    super.initState();
    final blokAbsensi = context.read<AbsensiBloc>();
    if (blokAbsensi.dataRelasiDimuat) {
      blokAbsensi.add(AbsensiEventLoadList());
    } else if (blokAbsensi.state is! AbsensiStateOptionsLoading) {
      blokAbsensi.add(AbsensiEventLoadOptions());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: const Header(title: 'Absensi'),
            body: Column(
              children: [
                TextButton(
                  onPressed: () => context.pushNamed(Routes.tambahAbsensi),
                  child: const Text('Tambah absensi'),
                ),
                Expanded(
                  child: BlocConsumer<AbsensiBloc, AbsensiState>(
                    listener: (context, state) {
                      if (state is AbsensiStateOptionsLoaded) {
                        context.read<AbsensiBloc>().add(AbsensiEventLoadList());
                      } else if (state is AbsensiStateError) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(state.message)));
                      }
                    },
                    builder: (context, state) {
                      if (state is AbsensiStateInitial) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is AbsensiStateOptionsLoading ||
                          state is AbsensiStateLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is AbsensiStateOptionsLoaded) {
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
                                  if (context
                                      .read<AbsensiBloc>()
                                      .dataRelasiDimuat) {
                                    context.read<AbsensiBloc>().add(
                                      AbsensiEventLoadList(),
                                    );
                                  } else {
                                    context.read<AbsensiBloc>().add(
                                      AbsensiEventLoadOptions(),
                                    );
                                  }
                                },
                                child: const Text('Coba lagi'),
                              ),
                            ],
                          ),
                        );
                      }

                      if (state is AbsensiStateLoadedList) {
                        if (state.absensi.isEmpty) {
                          return const Center(
                            child: Text('Belum ada data absensi.'),
                          );
                        }

                        return Column(
                          children: [
                            Expanded(
                              child: ListView.separated(
                                itemCount: state.absensi.length,
                                separatorBuilder: (context, indeks) =>
                                    const Divider(),
                                itemBuilder: (context, indeks) {
                                  final absensi = state.absensi[indeks];
                                  return ListTile(
                                    title: Text(
                                      '${absensi.mahasiswa?.nama ?? 'Mahasiswa tidak ditemukan'} · ${absensi.mataKuliah?.namaMataKuliah ?? 'Mata kuliah tidak ditemukan'}',
                                    ),
                                    subtitle: Text(
                                      '${absensi.dosen?.nama ?? 'Dosen tidak ditemukan'} · ${absensi.tanggal} · Pertemuan ${absensi.pertemuan} · ${absensi.status}',
                                    ),
                                    onTap: () {
                                      context.pushNamed(
                                        Routes.detailAbsensi,
                                        pathParameters: {
                                          'absensiId': absensi.id.toString(),
                                        },
                                      );
                                    },
                                  );
                                },
                              ),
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
          ),
        ),
      ],
    );
  }
}
