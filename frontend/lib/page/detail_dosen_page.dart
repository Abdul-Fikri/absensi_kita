import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DetailDosenPage extends StatelessWidget {
  const DetailDosenPage({super.key, required this.dosenId});

  final String dosenId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail dosen')),
      body: BlocConsumer<DosenBloc, DosenState>(
        listener: (context, state) {
          if (state is DosenStateDeleted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
            context.read<DosenBloc>().add(DosenEventLoadList('', 1));
            context.goNamed(Routes.dosen);
          } else if (state is DosenStateError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is DosenStateLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is DosenStateError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  TextButton(
                    onPressed: () {
                      context.read<DosenBloc>().add(DosenEventLoad(dosenId));
                    },
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            );
          }

          if (state is DosenStateLoaded &&
              state.dosen.id.toString() == dosenId) {
            return ListView(
              children: [
                ListTile(
                  title: const Text('Nama'),
                  subtitle: Text(state.dosen.nama),
                ),
                ListTile(
                  title: const Text('NIDN'),
                  subtitle: Text(state.dosen.nidn ?? 'Tidak diisi'),
                ),
                TextButton(
                  onPressed: () => context.pushNamed(
                    Routes.ubahDosen,
                    pathParameters: {'dosenId': dosenId},
                    extra: state.dosen,
                  ),
                  child: const Text('Ubah data'),
                ),
                TextButton(
                  onPressed: () {
                    context.read<DosenBloc>().add(DosenEventDelete(dosenId));
                  },
                  child: const Text('Hapus dosen'),
                ),
              ],
            );
          }

          if (state is DosenStateDeleted ||
              state is DosenStateSaved ||
              state is DosenStateUpdated) {
            return const SizedBox();
          }

          context.read<DosenBloc>().add(DosenEventLoad(dosenId));
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
