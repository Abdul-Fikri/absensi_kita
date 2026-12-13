import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('Halaman utama menampilkan menu fitur', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Absensi Mahasiswa'), findsOneWidget);
    expect(find.text('Data mahasiswa'), findsOneWidget);
    expect(find.text('Jadwal mata kuliah'), findsOneWidget);

    await tester.tap(find.text('Data mahasiswa'));
    await tester.pumpAndSettle();

    expect(find.text('Cari mahasiswa'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah mahasiswa'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah mahasiswa'), findsOneWidget);
    expect(find.text('NIM'), findsOneWidget);
    expect(find.text('Program studi'), findsOneWidget);
  });
}
