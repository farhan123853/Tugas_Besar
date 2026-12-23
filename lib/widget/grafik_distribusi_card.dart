import 'package:flutter/material.dart';
import '../model/pengiriman.dart';

/// Ringkasan numerik untuk proporsi status pengiriman dan okupansi gudang.
class RingkasanDistribusi {
  final int menungguPickup;
  final int dalamPerjalanan;
  final int diterima;
  final int lainnya;
  final int totalStok;
  final int kapasitasGudang;

  const RingkasanDistribusi({
    required this.menungguPickup,
    required this.dalamPerjalanan,
    required this.diterima,
    this.lainnya = 0,
    required this.totalStok,
    required this.kapasitasGudang,
  });

  factory RingkasanDistribusi.dariData({
    required List<Pengiriman> daftarPengiriman,
    required int totalStok,
    required int kapasitasGudang,
  }) {
    var menunggu = 0;
    var perjalanan = 0;
    var selesai = 0;
    var selainItu = 0;

    for (final p in daftarPengiriman) {
      switch (p.status) {
        case 'Menunggu Pickup':
          menunggu++;
          break;
        case 'Dalam Perjalanan':
          perjalanan++;
          break;
        case 'Diterima':
          selesai++;
          break;
        default:
          selainItu++;
      }
    }

    return RingkasanDistribusi(
      menungguPickup: menunggu,
      dalamPerjalanan: perjalanan,
      diterima: selesai,
      lainnya: selainItu,
      totalStok: totalStok < 0 ? 0 : totalStok,
      kapasitasGudang: kapasitasGudang < 0 ? 0 : kapasitasGudang,
    );
  }

  int get totalPengiriman =>
      menungguPickup + dalamPerjalanan + diterima + lainnya;

  double persentaseStatus(int jumlah) {
    if (totalPengiriman <= 0 || jumlah <= 0) return 0.0;
    return (jumlah / totalPengiriman).clamp(0.0, 1.0);
  }

  int persenStatus(int jumlah) => (persentaseStatus(jumlah) * 100).round();

  double get rasioOkupansiGudang {
    if (kapasitasGudang <= 0 || totalStok <= 0) return 0.0;
    return (totalStok / kapasitasGudang).clamp(0.0, 1.0);
  }

  int get persenOkupansiGudang => (rasioOkupansiGudang * 100).round();
}

/// Kartu grafik mini proporsi status pengiriman dan okupansi kapasitas gudang
/// berbasis widget Flutter murni (tanpa pustaka chart pihak ketiga).
class GrafikDistribusiCard extends StatelessWidget {
  final RingkasanDistribusi ringkasan;
  final String kodeGudang;

  const GrafikDistribusiCard({
    super.key,
    required this.ringkasan,
    this.kodeGudang = 'GD-BDG',
  });

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final tanpaAnimasi = MediaQuery.disableAnimationsOf(context);
    final durasi = tanpaAnimasi
        ? Duration.zero
        : const Duration(milliseconds: 520);

    final warnaKartu = gelap ? const Color(0xFF111827) : Colors.white;
    final warnaBorder = gelap
        ? const Color(0xFF1F2937)
        : const Color(0xFFE2E8F0);
    final warnaTeksUtama = gelap
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final warnaTeksSekunder = gelap
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
    final warnaTrack = gelap
        ? const Color(0xFF1F2937)
        : const Color(0xFFE2E8F0);

    final warnaMenunggu = gelap
        ? const Color(0xFFFBBF24)
        : const Color(0xFFB45309);
    final warnaPerjalanan = gelap
        ? const Color(0xFF60A5FA)
        : const Color(0xFF1D4ED8);
    final warnaDiterima = gelap
        ? const Color(0xFF4ADE80)
        : const Color(0xFF15803D);
    final warnaLainnya = gelap
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);
    final okupansiTinggi = ringkasan.persenOkupansiGudang >= 85;
    final warnaOkupansi = okupansiTinggi
        ? (gelap ? const Color(0xFFF87171) : const Color(0xFFB91C1C))
        : warnaPerjalanan;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaKartu,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: warnaBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Distribusi Status Pengiriman',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: warnaTeksUtama,
                  ),
                ),
              ),
              Text(
                '${ringkasan.totalPengiriman} resi',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: warnaTeksSekunder,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _BarDistribusi(
            label: 'Menunggu Pickup',
            jumlah: ringkasan.menungguPickup,
            rasio: ringkasan.persentaseStatus(ringkasan.menungguPickup),
            persen: ringkasan.persenStatus(ringkasan.menungguPickup),
            warnaBar: warnaMenunggu,
            warnaTrack: warnaTrack,
            warnaTeksUtama: warnaTeksUtama,
            warnaTeksSekunder: warnaTeksSekunder,
            durasi: durasi,
          ),
          const SizedBox(height: 10),
          _BarDistribusi(
            label: 'Dalam Perjalanan',
            jumlah: ringkasan.dalamPerjalanan,
            rasio: ringkasan.persentaseStatus(ringkasan.dalamPerjalanan),
            persen: ringkasan.persenStatus(ringkasan.dalamPerjalanan),
            warnaBar: warnaPerjalanan,
            warnaTrack: warnaTrack,
            warnaTeksUtama: warnaTeksUtama,
            warnaTeksSekunder: warnaTeksSekunder,
            durasi: durasi,
          ),
          const SizedBox(height: 10),
          _BarDistribusi(
            label: 'Diterima',
            jumlah: ringkasan.diterima,
            rasio: ringkasan.persentaseStatus(ringkasan.diterima),
            persen: ringkasan.persenStatus(ringkasan.diterima),
            warnaBar: warnaDiterima,
            warnaTrack: warnaTrack,
            warnaTeksUtama: warnaTeksUtama,
            warnaTeksSekunder: warnaTeksSekunder,
            durasi: durasi,
          ),
          if (ringkasan.lainnya > 0) ...[
            const SizedBox(height: 10),
            _BarDistribusi(
              label: 'Status Lainnya',
              jumlah: ringkasan.lainnya,
              rasio: ringkasan.persentaseStatus(ringkasan.lainnya),
              persen: ringkasan.persenStatus(ringkasan.lainnya),
              warnaBar: warnaLainnya,
              warnaTrack: warnaTrack,
              warnaTeksUtama: warnaTeksUtama,
              warnaTeksSekunder: warnaTeksSekunder,
              durasi: durasi,
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(height: 1, color: warnaBorder),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Okupansi Kapasitas $kodeGudang',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: warnaTeksUtama,
                  ),
                ),
              ),
              Text(
                '${ringkasan.totalStok} / ${ringkasan.kapasitasGudang} unit',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: warnaTeksSekunder,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _BarDistribusi(
            label: okupansiTinggi ? 'Hampir Penuh' : 'Kapasitas Terpakai',
            jumlah: null,
            rasio: ringkasan.rasioOkupansiGudang,
            persen: ringkasan.persenOkupansiGudang,
            warnaBar: warnaOkupansi,
            warnaTrack: warnaTrack,
            warnaTeksUtama: warnaTeksUtama,
            warnaTeksSekunder: warnaTeksSekunder,
            durasi: durasi,
          ),
        ],
      ),
    );
  }
}

class _BarDistribusi extends StatelessWidget {
  final String label;
  final int? jumlah;
  final double rasio;
  final int persen;
  final Color warnaBar;
  final Color warnaTrack;
  final Color warnaTeksUtama;
  final Color warnaTeksSekunder;
  final Duration durasi;

  const _BarDistribusi({
    required this.label,
    required this.jumlah,
    required this.rasio,
    required this.persen,
    required this.warnaBar,
    required this.warnaTrack,
    required this.warnaTeksUtama,
    required this.warnaTeksSekunder,
    required this.durasi,
  });

  @override
  Widget build(BuildContext context) {
    final keterangan = jumlah == null ? '$persen%' : '$jumlah ($persen%)';
    return Semantics(
      label: '$label: $keterangan',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: warnaBar,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: warnaTeksUtama,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                keterangan,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: warnaTeksSekunder,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Container(
              height: 8,
              width: double.infinity,
              color: warnaTrack,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: durasi,
                curve: Curves.easeOutCubic,
                widthFactor: rasio.clamp(0.0, 1.0),
                heightFactor: 1.0,
                alignment: Alignment.centerLeft,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: warnaBar,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
