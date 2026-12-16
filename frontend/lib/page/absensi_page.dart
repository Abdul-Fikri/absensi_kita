import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AbsensiPage extends StatelessWidget {
  const AbsensiPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Absensi')),
      body: Column(
        children: [
          TextButton(
            onPressed: () {
              final blokAbsensi = context.read<AbsensiBloc>();
              if (!blokAbsensi.dataRelasiDimuat &&
                  blokAbsensi.state is! AbsensiStateOptionsLoading) {
                blokAbsensi.add(AbsensiEventLoadOptions());
              }
              context.pushNamed(Routes.tambahAbsensi);
            },
            child: const Text('Tambah absensi'),
          ),
          Expanded(
            child: BlocConsumer<AbsensiBloc, AbsensiState>(
              listener: (context, state) {
                if (state is AbsensiStateOptionsLoaded) {
                  context.read<AbsensiBloc>().add(AbsensiEventLoadList(1));
                } else if (state is AbsensiStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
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
                            if (context.read<AbsensiBloc>().dataRelasiDimuat) {
                              context.read<AbsensiBloc>().add(
                                AbsensiEventLoadList(1),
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
                    return const Center(child: Text('Belum ada data absensi.'));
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${state.halamanSaatIni}/${state.jumlahHalaman} · ${state.jumlahData} absensi',
                          ),
                          Row(
                            children: [
                              IconButton(
                                onPressed: state.halamanSaatIni > 1
                                    ? () {
                                        context.read<AbsensiBloc>().add(
                                          AbsensiEventLoadList(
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
                                        context.read<AbsensiBloc>().add(
                                          AbsensiEventLoadList(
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
