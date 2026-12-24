import 'package:flutter/material.dart';
import '../data/pengiriman_repository.dart';
import '../model/pengiriman.dart';
import '../widget/kartu_pengiriman.dart';
import 'detail_pengiriman_page.dart';
import 'form_pengiriman_page.dart';

class DaftarPengirimanPage extends StatefulWidget {
  final bool modeGelap;
  final ValueChanged<bool>? onUbahModeGelap;
  final PengirimanRepository? repository;

  const DaftarPengirimanPage({
    super.key,
    this.modeGelap = false,
    this.onUbahModeGelap,
    this.repository,
  });

  @override
  State<DaftarPengirimanPage> createState() => _DaftarPengirimanPageState();
}

class _DaftarPengirimanPageState extends State<DaftarPengirimanPage> {
  List<Pengiriman> _daftar = [];
  String _filterStatus = 'Semua';
  bool _sedangMemuat = true;
  String? _pesanError;

  PengirimanRepository get _repo =>
      widget.repository ?? PengirimanRepository.instance;

  @override
  void initState() {
    super.initState();
    _muatData(isiAwal: true);
  }

  Future<void> _muatData({bool isiAwal = false}) async {
    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
    });
    try {
      if (isiAwal) {
        await _repo.isiDataAwalJikaKosong();
      }
      final hasil = await _repo.ambilSemua();
      if (!mounted) return;
      setState(() {
        _daftar = hasil;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal memuat data pengiriman: $e';
        _sedangMemuat = false;
      });
    }
  }

  List<Pengiriman> get _hasilSaring => _filterStatus == 'Semua'
      ? _daftar
      : _daftar.where((p) => p.status == _filterStatus).toList();

  Future<void> _bukaFormulir() async {
    final hasil = await Navigator.push<Pengiriman>(
      context,
      MaterialPageRoute(
        builder: (_) => FormPengirimanPage(
          daftarResiAda: _daftar.map((p) => p.resi).toList(),
          repository: _repo,
        ),
      ),
    );

    if (hasil != null) {
      await _muatData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pengiriman ${hasil.resi} berhasil ditambahkan'),
        ),
      );
    }
  }

  Widget _bangunIsi() {
    final skema = Theme.of(context).colorScheme;
    if (_sedangMemuat) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_pesanError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _pesanError!,
                textAlign: TextAlign.center,
                style: TextStyle(color: skema.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => _muatData(isiAwal: _daftar.isEmpty),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_daftar.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Belum ada data pengiriman',
                style: TextStyle(color: skema.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _bukaFormulir,
                child: const Text('Buat Pengiriman Pertama'),
              ),
            ],
          ),
        ),
      );
    }
    if (_hasilSaring.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada data pengiriman',
          style: TextStyle(color: skema.onSurfaceVariant),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => _muatData(),
      child: ListView.builder(
        itemCount: _hasilSaring.length,
        itemBuilder: (context, i) {
          final item = _hasilSaring[i];
          return KartuPengiriman(
            pengiriman: item,
            onTap: () async {
              final aksi = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailPengirimanPage(
                    pengiriman: item,
                    repository: _repo,
                  ),
                ),
              );
              await _muatData();
              if (aksi == 'HAPUS' && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Pengiriman ${item.resi} berhasil dihapus',
                    ),
                  ),
                );
              }
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const opsi = [
      'Semua',
      'Menunggu Pickup',
      'Dalam Perjalanan',
      'Tiba di Kota Tujuan',
      'Diterima',
    ];
    final skema = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Pengiriman'),
        actions: [
          if (widget.onUbahModeGelap != null)
            IconButton(
              tooltip: widget.modeGelap ? 'Mode Terang' : 'Mode Gelap',
              icon: Icon(
                widget.modeGelap
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: () => widget.onUbahModeGelap!(!widget.modeGelap),
            ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: opsi.map((o) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(o),
                    selected: _filterStatus == o,
                    onSelected: (_) => setState(() => _filterStatus = o),
                  ),
                );
              }).toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              'Menampilkan ${_hasilSaring.length} dari ${_daftar.length} data',
              style: TextStyle(
                fontSize: 13,
                color: skema.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(child: _bangunIsi()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormulir,
        backgroundColor: skema.primary,
        foregroundColor: skema.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Pengiriman Baru'),
      ),
    );
  }
}
