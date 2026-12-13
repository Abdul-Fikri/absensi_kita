import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailMahasiswaPage extends StatefulWidget {
  const DetailMahasiswaPage({super.key, required this.mahasiswaId});

  final String mahasiswaId;

  @override
  State<DetailMahasiswaPage> createState() => _DetailMahasiswaPageState();
}

class _DetailMahasiswaPageState extends State<DetailMahasiswaPage> {
  int? get _id => int.tryParse(widget.mahasiswaId);

  @override
  void initState() {
    super.initState();
    _muatDetail();
  }

  void _muatDetail() {
    final id = _id;
    if (id == null) {
      return;
    }
    context.read<MahasiswaBloc>().add(MahasiswaEventMuatDetail(id));
  }

  Future<void> _hapus(Mahasiswa mahasiswa) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus mahasiswa'),
        content: Text('Hapus data ${mahasiswa.nama}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin == true && mounted) {
      context.read<MahasiswaBloc>().add(MahasiswaEventHapus(mahasiswa.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = _id;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail mahasiswa')),
      body: BlocConsumer<MahasiswaBloc, MahasiswaState>(
        listener: (context, state) {
          if (state is MahasiswaStateTerhapus) {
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
          } else if (state is MahasiswaStateGagal) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.pesan)));
          }
        },
        builder: (context, state) {
          if (id == null) {
            return const Center(child: Text('ID mahasiswa tidak valid.'));
          }

          if (state is MahasiswaStateMemuat || state is MahasiswaStateAwal) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MahasiswaStateGagal) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.pesan, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _muatDetail,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is! MahasiswaStateDetailTerambil ||
              state.mahasiswa.id != id) {
            return const Center(child: CircularProgressIndicator());
          }

          final mahasiswa = state.mahasiswa;
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              CircleAvatar(
                radius: 36,
                child: Text(
                  mahasiswa.nama.characters.first.toUpperCase(),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 20),
              _BarisDetail(label: 'Nama', nilai: mahasiswa.nama),
              _BarisDetail(label: 'NIM', nilai: mahasiswa.nim),
              _BarisDetail(
                label: 'Program studi',
                nilai: mahasiswa.programStudi,
              ),
              _BarisDetail(
                label: 'Angkatan',
                nilai: mahasiswa.angkatan.toString(),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => context.pushNamed(
                  Routes.ubahMahasiswa,
                  pathParameters: {'mahasiswaId': id.toString()},
                  extra: mahasiswa,
                ),
                icon: const Icon(Icons.edit),
                label: const Text('Ubah data'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _hapus(mahasiswa),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus mahasiswa'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BarisDetail extends StatelessWidget {
  const _BarisDetail({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(title: Text(label), subtitle: Text(nilai)),
    );
  }
}
