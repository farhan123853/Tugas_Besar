import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../data/layanan_lokasi.dart';
import '../model/pengiriman.dart';

class PetaArmadaPage extends StatefulWidget {
  final List<Pengiriman> daftarPengiriman;

  const PetaArmadaPage({super.key, this.daftarPengiriman = const []});

  @override
  State<PetaArmadaPage> createState() => _PetaArmadaPageState();
}

class _PetaArmadaPageState extends State<PetaArmadaPage> {
  final _layanan = LayananLokasi();
  final _peta = MapController();

  // Titik acuan: Gudang Utama Bandung
  static const _gudang = LatLng(-6.8842, 107.5731);

  LatLng? _posisiSaya;
  String? _pesanError;
  double? _ketelitian;
  bool _sedangBacaPosisi = false;

  bool _tampilGudang = true;
  bool _tampilArmada = true;
  bool _tampilTitikDiterima = true;

  Future<void> _bacaPosisi() async {
    setState(() {
      _pesanError = null;
      _sedangBacaPosisi = true;
    });
    try {
      final Position p = await _layanan.posisiSekarang();
      if (!mounted) return;
      final titik = LatLng(p.latitude, p.longitude);
      setState(() {
        _posisiSaya = titik;
        _ketelitian = p.accuracy;
        _tampilArmada = true;
        _sedangBacaPosisi = false;
      });
      _peta.move(titik, 14);
    } on LokasiDitolak catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = e.pesan;
        _sedangBacaPosisi = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal membaca lokasi: $e';
        _sedangBacaPosisi = false;
      });
    }
  }

  void _tampilkanDetailTitik(Pengiriman p) {
    final jarakKm =
        _layanan.jarakMeter(
          _gudang.latitude,
          _gudang.longitude,
          p.latitudeDiterima!,
          p.longitudeDiterima!,
        ) /
        1000;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => DetailTitikDiterimaSheet(
        pengiriman: p,
        jarakKm: jarakKm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaPanel = gelap ? const Color(0xFF111827) : Colors.white;
    final warnaBorder = gelap
        ? const Color(0xFF1F2937)
        : const Color(0xFFE2E8F0);
    final warnaTeksUtama = gelap
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final warnaTeksSekunder = gelap
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
    final warnaAksen = gelap
        ? const Color(0xFF60A5FA)
        : const Color(0xFF1D4ED8);
    final warnaHijau = gelap
        ? const Color(0xFF4ADE80)
        : const Color(0xFF15803D);

    final jarak = _posisiSaya == null
        ? null
        : _layanan.jarakMeter(
            _gudang.latitude,
            _gudang.longitude,
            _posisiSaya!.latitude,
            _posisiSaya!.longitude,
          );
    final titikDiterima = widget.daftarPengiriman
        .where(
          (p) =>
              p.status == 'Diterima' &&
              p.latitudeDiterima != null &&
              p.longitudeDiterima != null,
        )
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Posisi Armada')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: warnaPanel,
              border: Border(bottom: BorderSide(color: warnaBorder)),
            ),
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                FilterChip(
                  label: const Text('Gudang'),
                  selected: _tampilGudang,
                  onSelected: (v) => setState(() => _tampilGudang = v),
                ),
                FilterChip(
                  label: const Text('Armada Saya'),
                  selected: _tampilArmada,
                  onSelected: (v) => setState(() => _tampilArmada = v),
                ),
                FilterChip(
                  label: Text('Titik Diterima (${titikDiterima.length})'),
                  selected: _tampilTitikDiterima,
                  onSelected: (v) => setState(() => _tampilTitikDiterima = v),
                ),
              ],
            ),
          ),
          if (_pesanError != null)
            Container(
              width: double.infinity,
              color: gelap ? const Color(0xFF450A0A) : const Color(0xFFFEF2F2),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 18,
                    color: gelap
                        ? const Color(0xFFFCA5A5)
                        : const Color(0xFFB91C1C),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _pesanError!,
                      style: TextStyle(
                        fontSize: 13,
                        color: gelap
                            ? const Color(0xFFFECACA)
                            : const Color(0xFF7F1D1D),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: FlutterMap(
              mapController: _peta,
              options: const MapOptions(
                initialCenter: _gudang,
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'id.ac.ulbi.silog',
                ),
                if (_tampilArmada && _tampilGudang && _posisiSaya != null)
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: [_gudang, _posisiSaya!],
                        strokeWidth: 3,
                        color: warnaAksen,
                      ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    if (_tampilGudang)
                      const Marker(
                        point: _gudang,
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.warehouse,
                          size: 34,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    if (_tampilArmada && _posisiSaya != null)
                      Marker(
                        point: _posisiSaya!,
                        width: 44,
                        height: 44,
                        child: Icon(
                          Icons.local_shipping,
                          size: 34,
                          color: warnaAksen,
                        ),
                      ),
                    if (_tampilTitikDiterima)
                      ...titikDiterima.map(
                        (p) => Marker(
                          point: LatLng(
                            p.latitudeDiterima!,
                            p.longitudeDiterima!,
                          ),
                          width: 118,
                          height: 60,
                          child: Semantics(
                            button: true,
                            label: 'Detail titik serah terima ${p.resi}',
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: () => _tampilkanDetailTitik(p),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      size: 32,
                                      color: warnaHijau,
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: warnaPanel,
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(color: warnaHijau),
                                      ),
                                      child: Text(
                                        p.resi,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: warnaTeksUtama,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                  backgroundColor: warnaPanel,
                  foregroundColor: warnaTeksSekunder,
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: warnaPanel,
              border: Border(top: BorderSide(color: warnaBorder)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_posisiSaya != null) ...[
                    Text(
                      'Koordinat: ${_posisiSaya!.latitude.toStringAsFixed(6)}, '
                      '${_posisiSaya!.longitude.toStringAsFixed(6)}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: warnaTeksUtama,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ketelitian: ${_ketelitian?.toStringAsFixed(0)} m | '
                      'Jarak dari gudang: ${(jarak! / 1000).toStringAsFixed(2)} km',
                      style: TextStyle(
                        fontSize: 12,
                        color: warnaTeksSekunder,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (titikDiterima.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Belum ada titik serah terima dengan koordinat GPS.',
                        style: TextStyle(
                          fontSize: 12,
                          color: warnaTeksSekunder,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        'Ketuk pin hijau pada peta untuk melihat detail dan foto bukti serah terima.',
                        style: TextStyle(
                          fontSize: 12,
                          color: warnaTeksSekunder,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: _sedangBacaPosisi ? null : _bacaPosisi,
                      icon: _sedangBacaPosisi
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.my_location),
                      label: const Text('Baca Posisi Saya'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Modal Bottom Sheet untuk menampilkan rincian pengiriman yang telah diterima
/// beserta koordinat presisi dan pratinjau foto bukti serah terima.
class DetailTitikDiterimaSheet extends StatelessWidget {
  final Pengiriman pengiriman;
  final double? jarakKm;

  const DetailTitikDiterimaSheet({
    super.key,
    required this.pengiriman,
    this.jarakKm,
  });

  Widget _barisDetail(
    String label,
    String nilai,
    Color warnaLabel,
    Color warnaNilai,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: warnaLabel),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: warnaNilai,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaLatar = gelap ? const Color(0xFF111827) : Colors.white;
    final warnaKartuSub = gelap
        ? const Color(0xFF0B1120)
        : const Color(0xFFF8FAFC);
    final warnaBorder = gelap
        ? const Color(0xFF1F2937)
        : const Color(0xFFE2E8F0);
    final warnaTeksUtama = gelap
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final warnaTeksSekunder = gelap
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
    final warnaHijauLatar = gelap
        ? const Color(0xFF052E16)
        : const Color(0xFFF0FDF4);
    final warnaHijauTeks = gelap
        ? const Color(0xFF86EFAC)
        : const Color(0xFF166534);
    final warnaHijauBorder = gelap
        ? const Color(0xFF15803D)
        : const Color(0xFF86EFAC);

    final koordinat =
        (pengiriman.latitudeDiterima != null &&
            pengiriman.longitudeDiterima != null)
        ? '${pengiriman.latitudeDiterima!.toStringAsFixed(6)}, '
              '${pengiriman.longitudeDiterima!.toStringAsFixed(6)}'
        : '-';
    final pelanggan = pengiriman.pelanggan;
    final penerima = pelanggan != null ? pelanggan.nama : 'Belum dicatat';

    return Container(
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: gelap
                        ? const Color(0xFF334155)
                        : const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pengiriman.resi,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: warnaTeksUtama,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: warnaHijauLatar,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: warnaHijauBorder),
                    ),
                    child: Text(
                      pengiriman.status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: warnaHijauTeks,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: warnaKartuSub,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: warnaBorder),
                ),
                child: Column(
                  children: [
                    _barisDetail(
                      'Nama Barang',
                      pengiriman.barang.nama,
                      warnaTeksSekunder,
                      warnaTeksUtama,
                    ),
                    _barisDetail(
                      'Kode / Jumlah',
                      '${pengiriman.barang.kode} (${pengiriman.jumlah} unit)',
                      warnaTeksSekunder,
                      warnaTeksUtama,
                    ),
                    _barisDetail(
                      'Penerima',
                      penerima,
                      warnaTeksSekunder,
                      warnaTeksUtama,
                    ),
                    if (pelanggan != null)
                      _barisDetail(
                        'Alamat',
                        pelanggan.alamatRingkas(),
                        warnaTeksSekunder,
                        warnaTeksUtama,
                      ),
                    _barisDetail(
                      'Koordinat',
                      koordinat,
                      warnaTeksSekunder,
                      warnaTeksUtama,
                    ),
                    if (jarakKm != null)
                      _barisDetail(
                        'Jarak dari Gudang',
                        '${jarakKm!.toStringAsFixed(2)} km',
                        warnaTeksSekunder,
                        warnaTeksUtama,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Foto Bukti Serah Terima',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: warnaTeksUtama,
                ),
              ),
              const SizedBox(height: 8),
              if (pengiriman.fotoBuktiBytes != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    pengiriman.fotoBuktiBytes!,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    semanticLabel:
                        'Foto bukti serah terima ${pengiriman.resi}',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  pengiriman.namaFotoBukti ?? 'Foto bukti tersimpan',
                  style: TextStyle(fontSize: 12, color: warnaTeksSekunder),
                ),
              ] else
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: warnaKartuSub,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: warnaBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.photo_outlined,
                        size: 22,
                        color: warnaTeksSekunder,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Foto bukti serah terima belum diunggah',
                          style: TextStyle(
                            fontSize: 13,
                            color: warnaTeksSekunder,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
