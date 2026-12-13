import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final _cariController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<MahasiswaBloc>().add(const MahasiswaEventMuatDaftar());
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  void _muatDaftar({int halaman = 1}) {
    context.read<MahasiswaBloc>().add(
      MahasiswaEventMuatDaftar(
        cari: _cariController.text.trim(),
        halaman: halaman,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mahasiswa'),
        actions: [
          IconButton(
            tooltip: 'Tambah mahasiswa',
            onPressed: () => context.pushNamed(Routes.tambahMahasiswa),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.pushNamed(Routes.tambahMahasiswa),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah mahasiswa'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _cariController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _muatDaftar(),
              decoration: InputDecoration(
                labelText: 'Cari mahasiswa',
                hintText: 'NIM, nama, atau program studi',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Cari',
                  onPressed: () => _muatDaftar(),
                  icon: const Icon(Icons.arrow_forward),
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: BlocConsumer<MahasiswaBloc, MahasiswaState>(
              listener: (context, state) {
                if (state is MahasiswaStateGagal) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(state.pesan)));
                }
              },
              builder: (context, state) {
                if (state is MahasiswaStateMemuat ||
                    state is MahasiswaStateAwal) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is MahasiswaStateGagal) {
                  return _PesanDaftar(
                    pesan: state.pesan,
                    saatTekan: () => _muatDaftar(),
                    labelTombol: 'Coba lagi',
                  );
                }

                if (state is! MahasiswaStateDaftarTerambil) {
                  return const Center(
                    child: Text('Daftar mahasiswa belum dimuat.'),
                  );
                }

                if (state.daftar.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => _muatDaftar(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada data mahasiswa.')),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async => _muatDaftar(
                          halaman: state.halamanSaatIni,
                        ),
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                          itemCount: state.daftar.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 8),
                          itemBuilder: (context, indeks) {
                            final mahasiswa = state.daftar[indeks];
                            return _KartuMahasiswa(
                              mahasiswa: mahasiswa,
                              saatTekan: () => context.pushNamed(
                                Routes.detailMahasiswa,
                                pathParameters: {
                                  'mahasiswaId': mahasiswa.id.toString(),
                                },
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    _NavigasiHalaman(
                      halamanSaatIni: state.halamanSaatIni,
                      jumlahHalaman: state.jumlahHalaman,
                      jumlahData: state.jumlahData,
                      saatPilihHalaman: (halaman) =>
                          _muatDaftar(halaman: halaman),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuMahasiswa extends StatelessWidget {
  const _KartuMahasiswa({required this.mahasiswa, required this.saatTekan});

  final Mahasiswa mahasiswa;
  final VoidCallback saatTekan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            mahasiswa.nama.isEmpty
                ? '?'
                : mahasiswa.nama.characters.first.toUpperCase(),
          ),
        ),
        title: Text(mahasiswa.nama),
        subtitle: Text(
          '${mahasiswa.nim} · ${mahasiswa.programStudi} · ${mahasiswa.angkatan}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: saatTekan,
      ),
    );
  }
}

class _NavigasiHalaman extends StatelessWidget {
  const _NavigasiHalaman({
    required this.halamanSaatIni,
    required this.jumlahHalaman,
    required this.jumlahData,
    required this.saatPilihHalaman,
  });

  final int halamanSaatIni;
  final int jumlahHalaman;
  final int jumlahData;
  final ValueChanged<int> saatPilihHalaman;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$jumlahData mahasiswa · Halaman $halamanSaatIni/$jumlahHalaman'),
            Row(
              children: [
                IconButton(
                  tooltip: 'Halaman sebelumnya',
                  onPressed: halamanSaatIni > 1
                      ? () => saatPilihHalaman(halamanSaatIni - 1)
                      : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Halaman berikutnya',
                  onPressed: halamanSaatIni < jumlahHalaman
                      ? () => saatPilihHalaman(halamanSaatIni + 1)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PesanDaftar extends StatelessWidget {
  const _PesanDaftar({
    required this.pesan,
    required this.saatTekan,
    required this.labelTombol,
  });

  final String pesan;
  final VoidCallback saatTekan;
  final String labelTombol;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: saatTekan, child: Text(labelTombol)),
          ],
        ),
      ),
    );
  }
}
