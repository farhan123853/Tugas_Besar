import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:silog_app/data/pengiriman_repository.dart';
import 'package:silog_app/model/barang.dart';
import 'package:silog_app/model/gudang.dart';
import 'package:silog_app/model/pelanggan.dart';
import 'package:silog_app/model/pengiriman.dart';
import 'package:silog_app/tampilan/daftar_pengiriman_page.dart';
import 'package:silog_app/tampilan/detail_pengiriman_page.dart';
import 'package:silog_app/tampilan/form_pengiriman_page.dart';

class _RepoGagal extends PengirimanRepository {
  _RepoGagal(super.db) : super.denganDatabase();

  @override
  Future<void> isiDataAwalJikaKosong() async {
    throw Exception('Koneksi database gagal');
  }
}

Future<void> _tungguDanPompa(WidgetTester tester) async {
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pump(const Duration(milliseconds: 350));
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pump(const Duration(milliseconds: 350));
}

void main() {
  late Database db;
  late PengirimanRepository repo;

  setUp(() async {
    db = await databaseFactoryMemory.openDatabase(
      'test_l3_${DateTime.now().microsecondsSinceEpoch}.db',
    );
    repo = PengirimanRepository.denganDatabase(db);
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets(
    'DaftarPengirimanPage memuat data awal dan tidak menampilkan ikon AppBar lama',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(home: DaftarPengirimanPage(repository: repo)),
      );

      // Kondisi memuat
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await _tungguDanPompa(tester);

      // Kondisi normal: 3 data contoh terisi oleh isiDataAwalJikaKosong
      expect(find.text('SLG-2026-0001'), findsOneWidget);
      expect(find.text('SLG-2026-0002'), findsOneWidget);
      expect(find.text('SLG-2026-0003'), findsOneWidget);

      // Ikon AppBar lama sudah dihapus
      expect(find.byIcon(Icons.qr_code_scanner), findsNothing);
      expect(find.byIcon(Icons.map_outlined), findsNothing);
      expect(find.byIcon(Icons.cloud_outlined), findsNothing);
      expect(find.byIcon(Icons.inventory_2_outlined), findsNothing);
    },
  );

  testWidgets(
    'DaftarPengirimanPage menampilkan kondisi kosong dengan tombol Buat Pengiriman Pertama',
    (tester) async {
      final satuItem = Pengiriman(
        resi: 'SLG-2026-0077',
        asal: Gudang(
          kode: 'GD-BDG',
          nama: 'Gudang Utama Bandung',
          kota: 'Bandung',
        ),
        kotaTujuan: 'Surabaya',
        barang: Barang(kode: 'B-01', nama: 'Kardus', hargaSatuan: 100000),
        jumlah: 1,
        tanggalKirim: DateTime(2026, 9, 10),
        status: 'Menunggu Pickup',
      );
      await tester.runAsync(() => repo.simpan(satuItem));

      await tester.pumpWidget(
        MaterialApp(home: DaftarPengirimanPage(repository: repo)),
      );
      await _tungguDanPompa(tester);

      expect(find.text('SLG-2026-0077'), findsOneWidget);
      await tester.tap(find.text('SLG-2026-0077'));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.byTooltip('Hapus Pengiriman'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await _tungguDanPompa(tester);

      expect(find.text('Belum ada data pengiriman'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Buat Pengiriman Pertama'),
        findsOneWidget,
      );
    },
  );

  testWidgets('DaftarPengirimanPage menampilkan kondisi gagal saat repo error', (
    tester,
  ) async {
    final repoGagal = _RepoGagal(db);

    await tester.pumpWidget(
      MaterialApp(home: DaftarPengirimanPage(repository: repoGagal)),
    );
    await _tungguDanPompa(tester);

    expect(find.textContaining('Gagal memuat data pengiriman'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Coba Lagi'), findsOneWidget);
  });

  testWidgets('FormPengirimanPage menyimpan pengiriman baru ke repository', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FormPengirimanPage(daftarResiAda: const [], repository: repo),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor Resi'),
      'SLG-2026-0099',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Barang'),
      'Monitor 24 Inch',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Berat Barang (kg)'),
      '3.5',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Harga Satuan (Rp)'),
      '1500000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Jumlah'),
      '2',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Nama Penerima'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nama Penerima'),
      'Siti Aminah',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Nomor Telepon'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nomor Telepon'),
      '081234567890',
    );
    await tester.scrollUntilVisible(
      find.widgetWithText(TextFormField, 'Alamat Lengkap'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Alamat Lengkap'),
      'Jl. Diponegoro No. 45, Surabaya',
    );

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Simpan Pengiriman'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan Pengiriman'));
    await _tungguDanPompa(tester);

    final tersimpan = await tester.runAsync(() => repo.ambilSemua());
    expect(tersimpan, isNotNull);
    expect(tersimpan!.length, 1);
    expect(tersimpan.first.resi, 'SLG-2026-0099');
    expect(tersimpan.first.barang.nama, 'Monitor 24 Inch');
    expect(tersimpan.first.pelanggan?.nama, 'Siti Aminah');
    expect(tersimpan.first.pelanggan?.telepon, '081234567890');
    expect(
      tersimpan.first.pelanggan?.alamat,
      'Jl. Diponegoro No. 45, Surabaya',
    );
  });

  testWidgets(
    'FormPengirimanPage memvalidasi field penerima wajib dan nomor telepon minimal 10 digit',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: FormPengirimanPage(daftarResiAda: const [], repository: repo),
        ),
      );

      await tester.scrollUntilVisible(
        find.widgetWithText(FilledButton, 'Simpan Pengiriman'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Simpan Pengiriman'));
      await tester.pump(const Duration(milliseconds: 200));

      await tester.scrollUntilVisible(
        find.text('Nama penerima wajib diisi'),
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Nama penerima wajib diisi'), findsOneWidget);
      expect(find.text('Nomor telepon wajib diisi'), findsOneWidget);
      expect(find.text('Alamat lengkap wajib diisi'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nomor Telepon'),
        '08123',
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Nomor telepon minimal 10 digit angka'), findsOneWidget);

      final tersimpan = await tester.runAsync(() => repo.ambilSemua());
      expect(tersimpan, isEmpty);
    },
  );

  testWidgets(
    'DetailPengirimanPage menampilkan kartu penerima dan aman untuk data lama tanpa pelanggan',
    (tester) async {
      const alamatPanjang =
          'Jl. Soekarno Hatta No. 999 Blok C2, Kecamatan Buah Batu, Bandung';
      final denganPelanggan = Pengiriman(
        resi: 'SLG-2026-0055',
        asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Utama Bandung', kota: 'Bandung'),
        kotaTujuan: 'Surabaya',
        barang: Barang(kode: 'B-01', nama: 'Kardus', hargaSatuan: 100000),
        jumlah: 1,
        tanggalKirim: DateTime(2026, 9, 10),
        pelanggan: Pelanggan(
          kode: 'PLG-1',
          nama: 'Budi Santoso',
          telepon: '081234567890',
          alamat: alamatPanjang,
        ),
        status: 'Menunggu Pickup',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPengirimanPage(
            pengiriman: denganPelanggan,
            repository: repo,
          ),
        ),
      );

      expect(find.text('DATA PENERIMA'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('081234567890'), findsOneWidget);
      expect(
        find.text('${alamatPanjang.substring(0, 37)}...'),
        findsOneWidget,
      );

      final tanpaPelanggan = Pengiriman(
        resi: 'SLG-2026-0056',
        asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Utama Bandung', kota: 'Bandung'),
        kotaTujuan: 'Surabaya',
        barang: Barang(kode: 'B-01', nama: 'Kardus', hargaSatuan: 100000),
        jumlah: 1,
        tanggalKirim: DateTime(2026, 9, 10),
        status: 'Menunggu Pickup',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: DetailPengirimanPage(
            pengiriman: tanpaPelanggan,
            repository: repo,
          ),
        ),
      );

      expect(find.text('DATA PENERIMA'), findsOneWidget);
      expect(find.text('Data penerima belum tersedia'), findsOneWidget);
    },
  );

  testWidgets('DetailPengirimanPage menyimpan perubahan status ke repository', (
    tester,
  ) async {
    final pengiriman = Pengiriman(
      resi: 'SLG-2026-0088',
      asal: Gudang(kode: 'GD-BDG', nama: 'Gudang Utama Bandung', kota: 'Bandung'),
      kotaTujuan: 'Surabaya',
      barang: Barang(kode: 'B-01', nama: 'Kardus', hargaSatuan: 100000),
      jumlah: 1,
      tanggalKirim: DateTime(2026, 9, 10),
      status: 'Menunggu Pickup',
    );
    await tester.runAsync(() => repo.simpan(pengiriman));

    await tester.pumpWidget(
      MaterialApp(
        home: DetailPengirimanPage(pengiriman: pengiriman, repository: repo),
      ),
    );

    await tester.ensureVisible(find.text('UBAH KE DALAM PERJALANAN'));
    await tester.tap(find.text('UBAH KE DALAM PERJALANAN'));
    await _tungguDanPompa(tester);

    final hasil = await tester.runAsync(() => repo.ambilSemua());
    expect(hasil, isNotNull);
    expect(hasil!.first.status, 'Dalam Perjalanan');
  });
}
