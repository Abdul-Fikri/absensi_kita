import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/routes/router.dart';
import 'package:material_ui/material_ui.dart';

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
}
