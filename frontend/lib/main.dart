import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/bloc/dosen_bloc.dart';
import 'package:frontend/bloc/jadwal_matakuliah_bloc.dart';
import 'package:frontend/bloc/mahasiswa_bloc.dart';
import 'package:frontend/bloc/mata_kuliah_bloc.dart';
import 'package:frontend/bloc/prodi_bloc.dart';
import 'package:frontend/routes/router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AbsensiBloc>(create: (context) => AbsensiBloc()),
        BlocProvider<DosenBloc>(create: (context) => DosenBloc()),
        BlocProvider<MataKuliahBloc>(create: (context) => MataKuliahBloc()),
        BlocProvider<JadwalMatakuliahBloc>(
          create: (context) => JadwalMatakuliahBloc(),
        ),
        BlocProvider<MahasiswaBloc>(create: (context) => MahasiswaBloc()),
        BlocProvider<ProdiBloc>(create: (context) => ProdiBloc()),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }
}
