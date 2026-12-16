import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/models/mata_kuliah.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormMataKuliahPage extends StatelessWidget {
  FormMataKuliahPage({super.key, this.mataKuliah})
    : kodeController = TextEditingController(
        text: mataKuliah?.kodeMataKuliah ?? '',
      ),
      namaController = TextEditingController(
        text: mataKuliah?.namaMataKuliah ?? '',
      ),
      sksController = TextEditingController(
        text: mataKuliah?.sks.toString() ?? '',
      );

  final MataKuliah? mataKuliah;
  final TextEditingController kodeController;
  final TextEditingController namaController;
  final TextEditingController sksController;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: Header(
              title: mataKuliah == null
                  ? 'Tambah mata kuliah'
                  : 'Ubah mata kuliah',
            ),
            body: BlocConsumer<MataKuliahBloc, MataKuliahState>(
              listener: (context, state) {
                if (state is MataKuliahStateSaved) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<MataKuliahBloc>().add(MataKuliahEventLoadList());
                  context.goNamed(Routes.mataKuliah);
                } else if (state is MataKuliahStateUpdated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data mata kuliah berhasil diubah.'),
                    ),
                  );
                  context.read<MataKuliahBloc>().add(
                    MataKuliahEventLoad(state.mataKuliah.id.toString()),
                  );
                  context.goNamed(
                    Routes.detailMataKuliah,
                    pathParameters: {
                      'mataKuliahId': state.mataKuliah.id.toString(),
                    },
                  );
                } else if (state is MataKuliahStateError) {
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
                        controller: kodeController,
                        decoration: const InputDecoration(
                          labelText: 'Kode mata kuliah',
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Kode mata kuliah wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama mata kuliah',
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Nama mata kuliah wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: sksController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'SKS'),
                        validator: (nilai) {
                          final sks = int.tryParse(nilai?.trim() ?? '');
                          if (sks == null || sks < 1 || sks > 255) {
                            return 'SKS harus berupa bilangan bulat 1 sampai 255.';
                          }
                          return null;
                        },
                      ),
                      TextButton.icon(
                        onPressed: state is MataKuliahStateLoading
                            ? null
                            : () {
                                if (formKey.currentState!.validate()) {
                                  final dataMataKuliah = MataKuliah(
                                    id: mataKuliah?.id,
                                    kodeMataKuliah: kodeController.text.trim(),
                                    namaMataKuliah: namaController.text.trim(),
                                    sks: int.parse(sksController.text.trim()),
                                  );

                                  if (mataKuliah == null) {
                                    context.read<MataKuliahBloc>().add(
                                      MataKuliahEventSave(dataMataKuliah),
                                    );
                                  } else {
                                    context.read<MataKuliahBloc>().add(
                                      MataKuliahEventUpdate(dataMataKuliah),
                                    );
                                  }
                                }
                              },
                        icon: const Icon(Icons.save),
                        label: Text(
                          state is MataKuliahStateLoading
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
