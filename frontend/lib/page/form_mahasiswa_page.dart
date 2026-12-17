import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/bloc/prodi_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormMahasiswaPage extends StatefulWidget {
  const FormMahasiswaPage({super.key, this.mahasiswa});

  final Mahasiswa? mahasiswa;

  @override
  State<FormMahasiswaPage> createState() => _FormMahasiswaPageState();
}

class _FormMahasiswaPageState extends State<FormMahasiswaPage> {
  late final TextEditingController nimController;
  late final TextEditingController namaController;
  late final TextEditingController angkatanController;
  final formKey = GlobalKey<FormState>();
  int? selectedProdiId;

  @override
  void initState() {
    super.initState();
    nimController = TextEditingController(text: widget.mahasiswa?.nim ?? '');
    namaController = TextEditingController(text: widget.mahasiswa?.nama ?? '');
    angkatanController = TextEditingController(
      text: widget.mahasiswa?.angkatan.toString() ?? '',
    );
    selectedProdiId = widget.mahasiswa?.prodi?.id ?? widget.mahasiswa?.prodiId;
    context.read<ProdiBloc>().add(ProdiEventLoadList());
  }

  @override
  void dispose() {
    nimController.dispose();
    namaController.dispose();
    angkatanController.dispose();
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
              title: widget.mahasiswa == null
                  ? 'Tambah mahasiswa'
                  : 'Ubah mahasiswa',
            ),
            body: BlocConsumer<MahasiswaBloc, MahasiswaState>(
              listener: (context, state) {
                if (state is MahasiswaStateSaved) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<MahasiswaBloc>().add(MahasiswaEventLoadList());
                  context.goNamed(Routes.mahasiswa);
                } else if (state is MahasiswaStateUpdated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data mahasiswa berhasil diubah.'),
                    ),
                  );
                  context.read<MahasiswaBloc>().add(
                    MahasiswaEventLoad(state.mahasiswa.id.toString()),
                  );
                  context.goNamed(
                    Routes.detailMahasiswa,
                    pathParameters: {
                      'mahasiswaId': state.mahasiswa.id.toString(),
                    },
                  );
                } else if (state is MahasiswaStateError) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                }
              },
              builder: (context, state) {
                return BlocBuilder<ProdiBloc, ProdiState>(
                  builder: (context, prodiState) {
                    if (prodiState is ProdiStateLoading ||
                        prodiState is ProdiStateInitial) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (prodiState is ProdiStateError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(prodiState.message),
                            TextButton(
                              onPressed: () => context.read<ProdiBloc>().add(
                                ProdiEventLoadList(),
                              ),
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (prodiState is! ProdiStateLoadedList) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final prodi = prodiState.prodi;
                    if (prodi.isEmpty) {
                      return const Center(
                        child: Text(
                          'Belum ada program studi. Tambahkan prodi terlebih dahulu.',
                        ),
                      );
                    }

                    return Form(
                      key: formKey,
                      child: ListView(
                        children: [
                          TextFormField(
                            controller: nimController,
                            decoration: const InputDecoration(labelText: 'NIM'),
                            validator: (nilai) {
                              if (nilai == null || nilai.trim().isEmpty) {
                                return 'NIM wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          TextFormField(
                            controller: namaController,
                            decoration: const InputDecoration(
                              labelText: 'Nama',
                            ),
                            validator: (nilai) {
                              if (nilai == null || nilai.trim().isEmpty) {
                                return 'Nama wajib diisi.';
                              }
                              return null;
                            },
                          ),
                          DropdownButtonFormField<int>(
                            initialValue:
                                prodi.any((item) => item.id == selectedProdiId)
                                ? selectedProdiId
                                : null,
                            decoration: const InputDecoration(
                              labelText: 'Pilih program studi',
                              hintText: 'Pilih dari data prodi',
                            ),
                            icon: const Icon(Icons.arrow_drop_down),
                            isExpanded: true,
                            items: prodi
                                .where((item) => item.id != null)
                                .map(
                                  (item) => DropdownMenuItem<int>(
                                    value: item.id,
                                    child: Text('${item.kode} - ${item.prodi}'),
                                  ),
                                )
                                .toList(),
                            onChanged: (id) {
                              setState(() {
                                selectedProdiId = id;
                              });
                            },
                            validator: (id) => id == null
                                ? 'Program studi wajib dipilih.'
                                : null,
                          ),
                          TextFormField(
                            controller: angkatanController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Angkatan',
                            ),
                            validator: (nilai) {
                              final angkatan = int.tryParse(nilai ?? '');
                              if (angkatan == null ||
                                  angkatan < 1901 ||
                                  angkatan > 2155) {
                                return 'Angkatan harus berupa tahun yang valid.';
                              }
                              return null;
                            },
                          ),
                          TextButton.icon(
                            onPressed: state is MahasiswaStateLoading
                                ? null
                                : () {
                                    if (formKey.currentState!.validate()) {
                                      final dataMahasiswa = Mahasiswa(
                                        id: widget.mahasiswa?.id,
                                        nim: nimController.text.trim(),
                                        nama: namaController.text.trim(),
                                        prodi: prodi.firstWhere(
                                          (item) => item.id == selectedProdiId,
                                        ),
                                        angkatan: int.parse(
                                          angkatanController.text,
                                        ),
                                      );

                                      if (widget.mahasiswa == null) {
                                        context.read<MahasiswaBloc>().add(
                                          MahasiswaEventSave(dataMahasiswa),
                                        );
                                      } else {
                                        context.read<MahasiswaBloc>().add(
                                          MahasiswaEventUpdate(dataMahasiswa),
                                        );
                                      }
                                    }
                                  },
                            icon: const Icon(Icons.save),
                            label: Text(
                              state is MahasiswaStateLoading
                                  ? 'Menyimpan...'
                                  : 'Simpan',
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
