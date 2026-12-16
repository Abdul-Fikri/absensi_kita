import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/prodi_bloc.dart';
import 'package:frontend/models/prodi.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormProdiPage extends StatelessWidget {
  FormProdiPage({super.key, this.prodi})
    : kodeController = TextEditingController(
        text: prodi?.kode ?? '',
      ),
      namaController = TextEditingController(
        text: prodi?.prodi ?? '',
      );

  final Prodi? prodi;
  final TextEditingController kodeController;
  final TextEditingController namaController;
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Sidebar(),
        Expanded(
          child: Scaffold(
            appBar: Header(
              title: prodi == null
                  ? 'Tambah program studi'
                  : 'Ubah program studi',
            ),
            body: BlocConsumer<ProdiBloc, ProdiState>(
              listener: (context, state) {
                if (state is ProdiStateSaved) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );

                  context.read<ProdiBloc>().add(ProdiEventLoadList());
                  context.goNamed(Routes.prodi);
                } else if (state is ProdiStateUpdated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Data program studi berhasil diubah.',
                      ),
                    ),
                  );

                  context.read<ProdiBloc>().add(
                    ProdiEventLoad(state.prodi.id.toString()),
                  );

                  context.goNamed(
                    Routes.detailProdi,
                    pathParameters: {
                      'prodiId': state.prodi.id.toString(),
                    },
                  );
                } else if (state is ProdiStateError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message)),
                  );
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
                          labelText: 'Kode program studi',
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Kode program studi wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        controller: namaController,
                        decoration: const InputDecoration(
                          labelText: 'Nama program studi',
                        ),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Nama program studi wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextButton.icon(
                        onPressed: state is ProdiStateLoading
                            ? null
                            : () {
                                if (formKey.currentState!.validate()) {
                                  final dataProdi = Prodi(
                                    id: prodi?.id,
                                    kode: kodeController.text.trim(),
                                    prodi: namaController.text.trim(),
                                  );

                                  if (prodi == null) {
                                    context.read<ProdiBloc>().add(
                                      ProdiEventSave(dataProdi),
                                    );
                                  } else {
                                    context.read<ProdiBloc>().add(
                                      ProdiEventUpdate(dataProdi),
                                    );
                                  }
                                }
                              },
                        icon: const Icon(Icons.save),
                        label: Text(
                          state is ProdiStateLoading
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
