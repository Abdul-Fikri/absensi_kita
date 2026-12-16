import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/models/absensi.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormAbsensiPage extends StatefulWidget {
  const FormAbsensiPage({super.key, this.absensi});

  final Absensi? absensi;

  @override
  State<FormAbsensiPage> createState() => _FormAbsensiPageState();
}

class _FormAbsensiPageState extends State<FormAbsensiPage> {
  late final TextEditingController mahasiswaIdController;
  late final TextEditingController dosenIdController;
  late final TextEditingController mataKuliahIdController;
  late final TextEditingController tanggalController;
  late final TextEditingController pertemuanController;
  late final TextEditingController statusController;
  late final TextEditingController keteranganController;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final blokAbsensi = context.read<AbsensiBloc>();
    if (!blokAbsensi.dataRelasiDimuat &&
        blokAbsensi.state is! AbsensiStateOptionsLoading) {
      blokAbsensi.add(AbsensiEventLoadOptions());
    }

    final absensi = widget.absensi;
    mahasiswaIdController = TextEditingController(
      text: absensi?.mahasiswaId.toString() ?? '',
    );
    dosenIdController = TextEditingController(
      text: absensi?.dosenId.toString() ?? '',
    );
    mataKuliahIdController = TextEditingController(
      text: absensi?.mataKuliahId.toString() ?? '',
    );
    tanggalController = TextEditingController(text: absensi?.tanggal ?? '');
    pertemuanController = TextEditingController(
      text: absensi?.pertemuan.toString() ?? '',
    );
    statusController = TextEditingController(text: absensi?.status ?? '');
    keteranganController = TextEditingController(
      text: absensi?.keterangan ?? '',
    );
  }

  @override
  void dispose() {
    mahasiswaIdController.dispose();
    dosenIdController.dispose();
    mataKuliahIdController.dispose();
    tanggalController.dispose();
    pertemuanController.dispose();
    statusController.dispose();
    keteranganController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: Header(
              title: widget.absensi == null ? 'Tambah absensi' : 'Ubah absensi',
            ),
            body: BlocConsumer<AbsensiBloc, AbsensiState>(
              listener: (context, state) {
                if (state is AbsensiStateSaved) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<AbsensiBloc>().add(AbsensiEventLoadList());
                  context.goNamed(Routes.absensi);
                } else if (state is AbsensiStateUpdated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data absensi berhasil diubah.'),
                    ),
                  );
                  context.read<AbsensiBloc>().add(
                    AbsensiEventLoad(state.absensi.id.toString()),
                  );
                  context.goNamed(
                    Routes.detailAbsensi,
                    pathParameters: {'absensiId': state.absensi.id.toString()},
                  );
                } else if (state is AbsensiStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                final blokAbsensi = context.read<AbsensiBloc>();
                if (!blokAbsensi.dataRelasiDimuat) {
                  if (state is AbsensiStateError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(state.message),
                          TextButton(
                            onPressed: () {
                              context.read<AbsensiBloc>().add(
                                AbsensiEventLoadOptions(),
                              );
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }
                  return const Center(child: CircularProgressIndicator());
                }

                return Form(
                  key: formKey,
                  child: ListView(
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: int.tryParse(mahasiswaIdController.text),
                        decoration: const InputDecoration(
                          labelText: 'Mahasiswa',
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
                        validator: (id) {
                          if (id == null) {
                            return 'Mahasiswa wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      DropdownButtonFormField<int>(
                        initialValue: int.tryParse(dosenIdController.text),
                        decoration: const InputDecoration(labelText: 'Dosen'),
                        items: blokAbsensi.daftarDosen
                            .map(
                              (dosen) => DropdownMenuItem<int>(
                                value: dosen.id,
                                child: Text(
                                  '${dosen.nama} (${dosen.nidn ?? 'NIDN tidak diisi'})',
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (id) {
                          dosenIdController.text = id?.toString() ?? '';
                        },
                        validator: (id) {
                          if (id == null) {
                            return 'Dosen wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      DropdownButtonFormField<int>(
                        initialValue: int.tryParse(mataKuliahIdController.text),
                        decoration: const InputDecoration(
                          labelText: 'Mata kuliah',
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
                        validator: (id) {
                          if (id == null) {
                            return 'Mata kuliah wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: tanggalController,
                        decoration: InputDecoration(
                          labelText: 'Tanggal',
                          hintText: 'YYYY-MM-DD',
                          suffixIcon: IconButton(
                            onPressed: () async {
                              final tanggalAwal =
                                  DateTime.tryParse(tanggalController.text) ??
                                  DateTime.now();
                              final tanggalDipilih = await showDatePicker(
                                context: context,
                                initialDate: tanggalAwal,
                                firstDate: DateTime(1900),
                                lastDate: DateTime(2100),
                              );
                              if (tanggalDipilih != null) {
                                tanggalController.text =
                                    '${tanggalDipilih.year.toString().padLeft(4, '0')}-${tanggalDipilih.month.toString().padLeft(2, '0')}-${tanggalDipilih.day.toString().padLeft(2, '0')}';
                              }
                            },
                            icon: const Icon(Icons.calendar_today),
                          ),
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Tanggal wajib diisi.';
                          }
                          final teksTanggal = nilai.trim();
                          final tanggal = DateTime.tryParse(teksTanggal);
                          if (!RegExp(r'^\d{4}-\d{2}-\d{2}$')
                                  .hasMatch(teksTanggal) ||
                              tanggal == null ||
                              tanggal.toIso8601String().substring(0, 10) !=
                                  teksTanggal) {
                            return 'Tanggal harus dalam format YYYY-MM-DD.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: pertemuanController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Pertemuan',
                        ),
                        validator: (nilai) {
                          final pertemuan = int.tryParse(nilai?.trim() ?? '');
                          if (pertemuan == null ||
                              pertemuan < 1 ||
                              pertemuan > 255) {
                            return 'Pertemuan harus berupa bilangan bulat 1 sampai 255.';
                          }
                          return null;
                        },
                      ),
                      DropdownButtonFormField<String>(
                        initialValue: statusController.text.isEmpty
                            ? null
                            : statusController.text,
                        decoration: const InputDecoration(labelText: 'Status'),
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
                        validator: (status) {
                          if (status == null) {
                            return 'Status wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: keteranganController,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan (opsional)',
                        ),
                        maxLines: 3,
                      ),
                      TextButton.icon(
                        onPressed: state is AbsensiStateLoading
                            ? null
                            : () {
                                if (formKey.currentState!.validate()) {
                                  final dataAbsensi = Absensi(
                                    id: widget.absensi?.id,
                                    mahasiswaId: int.parse(
                                      mahasiswaIdController.text,
                                    ),
                                    dosenId: int.parse(dosenIdController.text),
                                    mataKuliahId: int.parse(
                                      mataKuliahIdController.text,
                                    ),
                                    tanggal: tanggalController.text.trim(),
                                    pertemuan: int.parse(
                                      pertemuanController.text.trim(),
                                    ),
                                    status: statusController.text,
                                    keterangan:
                                        keteranganController.text.trim().isEmpty
                                        ? null
                                        : keteranganController.text.trim(),
                                  );

                                  if (widget.absensi == null) {
                                    context.read<AbsensiBloc>().add(
                                      AbsensiEventSave(dataAbsensi),
                                    );
                                  } else {
                                    context.read<AbsensiBloc>().add(
                                      AbsensiEventUpdate(dataAbsensi),
                                    );
                                  }
                                }
                              },
                        icon: const Icon(Icons.save),
                        label: Text(
                          state is AbsensiStateLoading
                              ? 'Menyimpan...'
                              : 'Simpan',
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
