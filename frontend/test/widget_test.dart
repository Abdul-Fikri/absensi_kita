import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frontend/bloc/absensi_bloc.dart';
import 'package:frontend/main.dart';
import 'package:frontend/models/dosen.dart';
import 'package:frontend/models/mahasiswa.dart';
import 'package:frontend/models/mata_kuliah.dart';
import 'package:frontend/page/absensi_page.dart';
import 'package:frontend/page/detail_absensi_page.dart';
import 'package:frontend/page/form_absensi_page.dart';
import 'package:frontend/routes/router.dart';
import 'package:material_ui/material_ui.dart';

class _AbsensiBlocPencatat extends AbsensiBloc {
  final List<AbsensiEvent> events = [];

  @override
  void add(AbsensiEvent event) {
    events.add(event);
  }
}

void main() {
  testWidgets('Halaman utama menampilkan menu fitur', (tester) async {
    router.go('/');
    await tester.pumpWidget(const MyApp());

    expect(find.text('Absensi Mahasiswa'), findsOneWidget);
    expect(find.text('Data mahasiswa'), findsOneWidget);
    await tester.tap(find.text('Data mahasiswa'));
    await tester.pumpAndSettle();

    expect(find.text('Cari mahasiswa'), findsOneWidget);

    await tester.tap(find.text('Tambah mahasiswa'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah mahasiswa'), findsOneWidget);
    expect(find.text('NIM'), findsOneWidget);
    expect(find.text('Program studi'), findsOneWidget);
  });

  testWidgets('Dosen dapat dibuka dari Home dan form tambah tersedia', (
    tester,
  ) async {
    router.go('/');
    await tester.pumpWidget(const MyApp());

    expect(find.text('Data dosen'), findsOneWidget);
    await tester.tap(find.text('Data dosen'));
    await tester.pumpAndSettle();

    expect(find.text('Cari dosen'), findsOneWidget);
    await tester.tap(find.text('Tambah dosen'));
    await tester.pumpAndSettle();

    expect(find.text('NIDN'), findsOneWidget);
    expect(find.text('Nama'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), '   ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Nama wajib diisi.'), findsOneWidget);
  });

  testWidgets('Mata kuliah dapat dibuka dan form memvalidasi field serta SKS', (
    tester,
  ) async {
    router.go('/');
    await tester.pumpWidget(const MyApp());

    expect(find.text('Data mata kuliah'), findsOneWidget);
    await tester.tap(find.text('Data mata kuliah'));
    await tester.pumpAndSettle();

    expect(find.text('Cari mata kuliah'), findsOneWidget);
    await tester.tap(find.text('Tambah mata kuliah'));
    await tester.pumpAndSettle();

    expect(find.text('Kode mata kuliah'), findsOneWidget);
    expect(find.text('Nama mata kuliah'), findsOneWidget);
    expect(find.text('SKS'), findsOneWidget);

    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kode mata kuliah wajib diisi.'), findsOneWidget);
    expect(find.text('Nama mata kuliah wajib diisi.'), findsOneWidget);
    expect(
      find.text('SKS harus berupa bilangan bulat 1 sampai 255.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(0), '   ');
    await tester.enterText(find.byType(TextFormField).at(1), '   ');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Kode mata kuliah wajib diisi.'), findsOneWidget);
    expect(find.text('Nama mata kuliah wajib diisi.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'IF101');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Dasar Pemrograman',
    );
    for (final nilai in ['0', '-1', '1.5', '256', 'teks']) {
      await tester.enterText(find.byType(TextFormField).at(2), nilai);
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(
        find.text('SKS harus berupa bilangan bulat 1 sampai 255.'),
        findsOneWidget,
      );
    }
  });

  testWidgets('Absensi dapat dibuka dari Home dan daftar ditampilkan', (
    tester,
  ) async {
    router.go('/');
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Data absensi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Cari absensi'), findsOneWidget);
    expect(find.text('Filter absensi'), findsOneWidget);
  });

  testWidgets('Form absensi memvalidasi pilihan dan menyediakan opsi relasi', (
    tester,
  ) async {
    final blokAbsensi = AbsensiBloc()
      ..dataRelasiDimuat = true
      ..daftarMahasiswa.add(
        Mahasiswa(
          id: 7,
          nim: '2024001',
          nama: 'Alya Putri',
          programStudi: 'Informatika',
          angkatan: 2024,
        ),
      )
      ..daftarDosen.add(Dosen(id: 12, nidn: '0012345678', nama: 'Contoh Dosen'))
      ..daftarMataKuliah.add(
        MataKuliah(
          id: 22,
          kodeMataKuliah: 'IF101',
          namaMataKuliah: 'Dasar Pemrograman',
          sks: 3,
        ),
      );

    await tester.pumpWidget(
      BlocProvider<AbsensiBloc>(
        create: (context) => blokAbsensi,
        child: MaterialApp(home: FormAbsensiPage()),
      ),
    );
    expect(find.byType(DropdownButtonFormField<int>), findsNWidgets(3));

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Mahasiswa wajib dipilih.'), findsOneWidget);
    expect(find.text('Dosen wajib dipilih.'), findsOneWidget);
    expect(find.text('Mata kuliah wajib dipilih.'), findsOneWidget);
    expect(find.text('Tanggal wajib diisi.'), findsOneWidget);
    expect(
      find.text('Pertemuan harus berupa bilangan bulat 1 sampai 255.'),
      findsOneWidget,
    );
    expect(find.text('Status wajib dipilih.'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, 1000));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<int>).at(0));
    await tester.pumpAndSettle();
    expect(find.text('Alya Putri (2024001)'), findsOneWidget);
    await tester.tap(find.text('Alya Putri (2024001)'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<int>).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Contoh Dosen (0012345678)'), findsOneWidget);
    await tester.tap(find.text('Contoh Dosen (0012345678)'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<int>).at(2));
    await tester.pumpAndSettle();
    expect(find.text('Dasar Pemrograman (IF101)'), findsOneWidget);
    await tester.tap(find.text('Dasar Pemrograman (IF101)'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('Hadir'), findsOneWidget);
    expect(find.text('Izin'), findsOneWidget);
    expect(find.text('Sakit'), findsOneWidget);
    expect(find.text('Alpa'), findsOneWidget);
    await tester.tap(find.text('Hadir'));
    await tester.pumpAndSettle();

    for (final nilai in ['0', '-1', '1.5', '256', 'teks']) {
      await tester.ensureVisible(find.byType(TextFormField).at(1));
      await tester.enterText(find.byType(TextFormField).at(1), nilai);
      await tester.ensureVisible(find.text('Simpan'));
      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();
      expect(
        find.text('Pertemuan harus berupa bilangan bulat 1 sampai 255.'),
        findsOneWidget,
      );
    }
  });

  testWidgets('Builder halaman Absensi tidak mengirim event saat rebuild', (
    tester,
  ) async {
    final blokAbsensi = _AbsensiBlocPencatat();

    await tester.pumpWidget(
      BlocProvider<AbsensiBloc>.value(
        value: blokAbsensi,
        child: MaterialApp(home: AbsensiPage()),
      ),
    );
    await tester.pump();
    expect(blokAbsensi.events, isEmpty);

    await tester.pumpWidget(
      BlocProvider<AbsensiBloc>.value(
        value: blokAbsensi,
        child: MaterialApp(home: FormAbsensiPage()),
      ),
    );
    await tester.pump();
    expect(blokAbsensi.events, isEmpty);

    await tester.pumpWidget(
      BlocProvider<AbsensiBloc>.value(
        value: blokAbsensi,
        child: MaterialApp(home: DetailAbsensiPage(absensiId: '44')),
      ),
    );
    await tester.pump();
    expect(blokAbsensi.events, isEmpty);
  });
}
