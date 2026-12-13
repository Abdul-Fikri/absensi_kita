import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailMataKuliahPage extends StatelessWidget {
  const DetailMataKuliahPage({super.key, required this.mataKuliahId});

  final String mataKuliahId;

  @override
  Widget build(BuildContext context) {
    final blokMataKuliah = context.read<MataKuliahBloc>();
    return PopScope<void>(
      onPopInvokedWithResult: (didPop, hasil) {
        if (didPop) {
          blokMataKuliah.add(MataKuliahEventLoadList('', 1));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Detail mata kuliah')),
        body: BlocConsumer<MataKuliahBloc, MataKuliahState>(
          listener: (context, state) {
            if (state is MataKuliahStateDeleted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
              context.goNamed(Routes.mataKuliah);
            } else if (state is MataKuliahStateError) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is MataKuliahStateLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MataKuliahStateError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(state.message),
                    TextButton(
                      onPressed: () {
                        context.read<MataKuliahBloc>().add(
                          MataKuliahEventLoad(mataKuliahId),
                        );
                      },
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              );
            }

            if (state is MataKuliahStateLoaded &&
                state.mataKuliah.id.toString() == mataKuliahId) {
              return ListView(
                children: [
                  ListTile(
                    title: const Text('Kode mata kuliah'),
                    subtitle: Text(state.mataKuliah.kodeMataKuliah),
                  ),
                  ListTile(
                    title: const Text('Nama mata kuliah'),
                    subtitle: Text(state.mataKuliah.namaMataKuliah),
                  ),
                  ListTile(
                    title: const Text('SKS'),
                    subtitle: Text(state.mataKuliah.sks.toString()),
                  ),
                  TextButton(
                    onPressed: () {
                      context.pushNamed(
                        Routes.ubahMataKuliah,
                        pathParameters: {'mataKuliahId': mataKuliahId},
                        extra: state.mataKuliah,
                      );
                    },
                    child: const Text('Ubah data'),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<MataKuliahBloc>().add(
                        MataKuliahEventDelete(mataKuliahId),
                      );
                    },
                    child: const Text('Hapus mata kuliah'),
                  ),
                ],
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
