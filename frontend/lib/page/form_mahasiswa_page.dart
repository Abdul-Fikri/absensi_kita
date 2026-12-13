import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class FormMahasiswaPage extends StatefulWidget {
  const FormMahasiswaPage({super.key, this.mahasiswa});

  final Mahasiswa? mahasiswa;

  @override
  State<FormMahasiswaPage> createState() => _FormMahasiswaPageState();
}

class _FormMahasiswaPageState extends State<FormMahasiswaPage> {
  final _kunciForm = GlobalKey<FormState>();
  late final TextEditingController _nimController;
  late final TextEditingController _namaController;
  late final TextEditingController _programStudiController;
  late final TextEditingController _angkatanController;
  bool _sedangMengirim = false;

  bool get _sedangMengubah => widget.mahasiswa != null;

  @override
  void initState() {
    super.initState();
    final mahasiswa = widget.mahasiswa;
    _nimController = TextEditingController(text: mahasiswa?.nim ?? '');
    _namaController = TextEditingController(text: mahasiswa?.nama ?? '');
    _programStudiController = TextEditingController(
      text: mahasiswa?.programStudi ?? '',
    );
    _angkatanController = TextEditingController(
      text: mahasiswa?.angkatan.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nimController.dispose();
    _namaController.dispose();
    _programStudiController.dispose();
    _angkatanController.dispose();
    super.dispose();
  }

  void _simpan() {
    if (!_kunciForm.currentState!.validate()) {
      return;
    }

    final mahasiswa = Mahasiswa(
      id: widget.mahasiswa?.id,
      nim: _nimController.text.trim(),
      nama: _namaController.text.trim(),
      programStudi: _programStudiController.text.trim(),
      angkatan: int.parse(_angkatanController.text.trim()),
    );
    final bloc = context.read<MahasiswaBloc>();

    setState(() => _sedangMengirim = true);
    if (_sedangMengubah) {
      bloc.add(
        MahasiswaEventUbah(id: widget.mahasiswa!.id!, mahasiswa: mahasiswa),
      );
    } else {
      bloc.add(MahasiswaEventSimpan(mahasiswa));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_sedangMengubah ? 'Ubah mahasiswa' : 'Tambah mahasiswa'),
      ),
      body: BlocConsumer<MahasiswaBloc, MahasiswaState>(
        listener: (context, state) {
          if (state is MahasiswaStateTersimpan) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.pesan)));
            context.read<MahasiswaBloc>().add(
              const MahasiswaEventMuatDaftar(),
            );
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(Routes.mahasiswa);
            }
          } else if (state is MahasiswaStateDiubah) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.pesan)));
            context.read<MahasiswaBloc>().add(
              MahasiswaEventMuatDetail(state.id),
            );
            if (context.canPop()) {
              context.pop();
            } else {
              context.goNamed(
                Routes.detailMahasiswa,
                pathParameters: {'mahasiswaId': state.id.toString()},
              );
            }
          } else if (state is MahasiswaStateGagal) {
            setState(() => _sedangMengirim = false);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.pesan)));
          }
        },
        builder: (context, state) {
          return Form(
            key: _kunciForm,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextFormField(
                  controller: _nimController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'NIM',
                    border: OutlineInputBorder(),
                  ),
                  validator: (nilai) => _wajib(nilai, 'NIM'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _namaController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(),
                  ),
                  validator: (nilai) => _wajib(nilai, 'Nama'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _programStudiController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Program studi',
                    border: OutlineInputBorder(),
                  ),
                  validator: (nilai) => _wajib(nilai, 'Program studi'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _angkatanController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Angkatan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (nilai) {
                    final wajib = _wajib(nilai, 'Angkatan');
                    if (wajib != null) {
                      return wajib;
                    }
                    final angkatan = int.tryParse(nilai!.trim());
                    if (angkatan == null ||
                        angkatan < 1901 ||
                        angkatan > 2155) {
                      return 'Masukkan tahun angkatan yang valid.';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _simpan(),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _sedangMengirim ? null : _simpan,
                  icon: _sedangMengirim
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_sedangMengubah ? 'Simpan perubahan' : 'Simpan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String? _wajib(String? nilai, String namaField) {
    if (nilai == null || nilai.trim().isEmpty) {
      return '$namaField wajib diisi.';
    }
    return null;
  }
}
