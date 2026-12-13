import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AbsensiPage extends StatelessWidget {
  AbsensiPage({super.key});

  final cariController = TextEditingController();
  final tanggalController = TextEditingController();
  final mahasiswaIdController = TextEditingController();
  final dosenIdController = TextEditingController();
  final mataKuliahIdController = TextEditingController();
  final statusController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Absensi')),
      body: Column(
        children: [
          TextField(
            controller: cariController,
            decoration: InputDecoration(
              labelText: 'Cari absensi',
              suffixIcon: IconButton(
                onPressed: () {
                  context.read<AbsensiBloc>().add(
                    AbsensiEventLoadList(
                      cariController.text,
                      1,
                      tanggalController.text,
                      mahasiswaIdController.text,
                      dosenIdController.text,
                      mataKuliahIdController.text,
                      statusController.text,
                    ),
                  );
                },
                icon: const Icon(Icons.search),
              ),
            ),
            onSubmitted: (nilai) {
              context.read<AbsensiBloc>().add(
                AbsensiEventLoadList(
                  nilai,
                  1,
                  tanggalController.text,
                  mahasiswaIdController.text,
                  dosenIdController.text,
                  mataKuliahIdController.text,
                  statusController.text,
                ),
              );
            },
          ),
          ExpansionTile(
            title: const Text('Filter absensi'),
            children: [
              TextField(
                controller: tanggalController,
                decoration: const InputDecoration(
                  labelText: 'Filter tanggal',
                  hintText: 'YYYY-MM-DD',
                ),
              ),
              BlocBuilder<AbsensiBloc, AbsensiState>(
                builder: (context, state) {
                  final blokAbsensi = context.read<AbsensiBloc>();
                  return Column(
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: int.tryParse(mahasiswaIdController.text),
                        decoration: const InputDecoration(
                          labelText: 'Filter mahasiswa',
                        ),
                        items: blokAbsensi.daftarMahasiswa
                            .map(
                              (mahasiswa) => DropdownMenuItem<int>(
                                value: mahasiswa.id,
                                child: Text(
                                  '${mahasiswa.nama} (${mahasiswa.nim})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          mahasiswaIdController.text = id?.toString() ?? '';
                        },
                      ),
                      DropdownButtonFormField<int>(
                        initialValue: int.tryParse(dosenIdController.text),
                        decoration: const InputDecoration(
                          labelText: 'Filter dosen',
                        ),
                        items: blokAbsensi.daftarDosen
                            .map(
                              (dosen) => DropdownMenuItem<int>(
                                value: dosen.id,
                                child: Text(dosen.nama),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          dosenIdController.text = id?.toString() ?? '';
                        },
                      ),
                      DropdownButtonFormField<int>(
                        initialValue: int.tryParse(mataKuliahIdController.text),
                        decoration: const InputDecoration(
                          labelText: 'Filter mata kuliah',
                        ),
                        items: blokAbsensi.daftarMataKuliah
                            .map(
                              (mataKuliah) => DropdownMenuItem<int>(
                                value: mataKuliah.id,
                                child: Text(
                                  '${mataKuliah.namaMataKuliah} (${mataKuliah.kodeMataKuliah})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          mataKuliahIdController.text = id?.toString() ?? '';
                        },
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: statusController.text.isEmpty
                            ? null
                            : statusController.text,
                        decoration: const InputDecoration(
                          labelText: 'Filter status',
                        ),
                        items: ['Hadir', 'Izin', 'Sakit', 'Alpa']
                            .map(
                              (status) => DropdownMenuItem<String>(
                                value: status,
                                child: Text(status),
                              ),
                            )
                            .toList(),
                        onChanged: (status) {
                          statusController.text = status ?? '';
                        },
                      ),
                    ],
                  );
                },
              ),
              TextButton(
                onPressed: () {
                  context.read<AbsensiBloc>().add(
                    AbsensiEventLoadList(
                      cariController.text,
                      1,
                      tanggalController.text,
                      mahasiswaIdController.text,
                      dosenIdController.text,
                      mataKuliahIdController.text,
                      statusController.text,
                    ),
                  );
                },
                child: const Text('Terapkan filter'),
              ),
            ],
          ),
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
                  context.read<AbsensiBloc>().add(
                    AbsensiEventLoadList('', 1, '', '', '', '', ''),
                  );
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
                                AbsensiEventLoadList(
                                  cariController.text,
                                  1,
                                  tanggalController.text,
                                  mahasiswaIdController.text,
                                  dosenIdController.text,
                                  mataKuliahIdController.text,
                                  statusController.text,
                                ),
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
                                context.read<AbsensiBloc>().add(
                                  AbsensiEventLoad(absensi.id.toString()),
                                );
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
                                            cariController.text,
                                            state.halamanSaatIni - 1,
                                            tanggalController.text,
                                            mahasiswaIdController.text,
                                            dosenIdController.text,
                                            mataKuliahIdController.text,
                                            statusController.text,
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
                                            cariController.text,
                                            state.halamanSaatIni + 1,
                                            tanggalController.text,
                                            mahasiswaIdController.text,
                                            dosenIdController.text,
                                            mataKuliahIdController.text,
                                            statusController.text,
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
