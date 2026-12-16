import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/routes/router.dart';
import 'package:frontend/widgets/header.dart';
import 'package:frontend/widgets/sidebar.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormDosenPage extends StatelessWidget {
  FormDosenPage({super.key, this.dosen})
    : nidnController = TextEditingController(text: dosen?.nidn ?? ''),
      namaController = TextEditingController(text: dosen?.nama ?? '');

  final Dosen? dosen;
  final TextEditingController nidnController;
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
              title: dosen == null ? 'Tambah dosen' : 'Ubah dosen',
            ),
            body: BlocConsumer<DosenBloc, DosenState>(
              listener: (context, state) {
                if (state is DosenStateSaved) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(state.message)));
                  context.read<DosenBloc>().add(DosenEventLoadList());
                  context.goNamed(Routes.dosen);
                } else if (state is DosenStateUpdated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data dosen berhasil diubah.'),
                    ),
                  );
                  context.read<DosenBloc>().add(
                    DosenEventLoad(state.dosen.id.toString()),
                  );
                  context.goNamed(
                    Routes.detailDosen,
                    pathParameters: {'dosenId': state.dosen.id.toString()},
                  );
                } else if (state is DosenStateError) {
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
                        controller: nidnController,
                        decoration: const InputDecoration(labelText: 'NIDN'),
                      ),
                      TextFormField(
                        controller: namaController,
                        decoration: const InputDecoration(labelText: 'Nama'),
                        validator: (nilai) {
                          if (nilai == null || nilai.trim().isEmpty) {
                            return 'Nama wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      TextButton.icon(
                        onPressed: state is DosenStateLoading
                            ? null
                            : () {
                                if (formKey.currentState!.validate()) {
                                  final dataDosen = Dosen(
                                    id: dosen?.id,
                                    nidn: nidnController.text.trim().isEmpty
                                        ? null
                                        : nidnController.text,
                                    nama: namaController.text,
                                  );

                                  if (dosen == null) {
                                    context.read<DosenBloc>().add(
                                      DosenEventSave(dataDosen),
                                    );
                                  } else {
                                    context.read<DosenBloc>().add(
                                      DosenEventUpdate(dataDosen),
                                    );
                                  }
                                }
                              },
                        icon: const Icon(Icons.save),
                        label: Text(
                          state is DosenStateLoading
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
