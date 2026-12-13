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
}
