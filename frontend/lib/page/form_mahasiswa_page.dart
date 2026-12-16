import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormMahasiswaPage extends StatelessWidget {
  FormMahasiswaPage({super.key, this.mahasiswa})
    : nimController = TextEditingController(text: mahasiswa?.nim ?? ''),
      namaController = TextEditingController(text: mahasiswa?.nama ?? ''),
      programStudiController = TextEditingController(
        text: mahasiswa?.programStudi ?? '',
      ),
      angkatanController = TextEditingController(
        text: mahasiswa?.angkatan.toString() ?? '',
      );

  final Mahasiswa? mahasiswa;
  final TextEditingController nimController;
  final TextEditingController namaController;
  final TextEditingController programStudiController;
  final TextEditingController angkatanController;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: Header(
              title: mahasiswa == null ? 'Tambah mahasiswa' : 'Ubah mahasiswa',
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
                return Form(
                  key: formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: nimController,
                        decoration: const InputDecoration(labelText: 'NIM'),
                        validator: (nilai) {
                          if (nilai == null || nilai.isEmpty) {
                            return 'NIM wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: namaController,
                        decoration: const InputDecoration(labelText: 'Nama'),
                        validator: (nilai) {
                          if (nilai == null || nilai.isEmpty) {
                            return 'Nama wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: programStudiController,
                        decoration: const InputDecoration(
                          labelText: 'Program studi',
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.isEmpty) {
                            return 'Program studi wajib diisi.';
                          }
                          return null;
                        },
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
                                    id: mahasiswa?.id,
                                    nim: nimController.text,
                                    nama: namaController.text,
                                    programStudi: programStudiController.text,
                                    angkatan: int.parse(
                                      angkatanController.text,
                                    ),
                                  );

                                  if (mahasiswa == null) {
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
            ),
          ),
        ),
      ],
    );
  }
}
