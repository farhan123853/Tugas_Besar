import 'package:flutter/material.dart';
import '../data/penyimpanan_aman.dart';
import '../data/preferensi.dart';

class ProfilPengaturanPage extends StatefulWidget {
  final bool modeGelap;
  final ValueChanged<bool>? onUbahModeGelap;
  final Preferensi? preferensi;
  final PenyimpananAman? penyimpananAman;
  final VoidCallback? onProfilDiubah;

  const ProfilPengaturanPage({
    super.key,
    required this.modeGelap,
    this.onUbahModeGelap,
    this.preferensi,
    this.penyimpananAman,
    this.onProfilDiubah,
  });

  @override
  State<ProfilPengaturanPage> createState() => _ProfilPengaturanPageState();
}

class _ProfilPengaturanPageState extends State<ProfilPengaturanPage> {
  final _formProfilKey = GlobalKey<FormState>();
  final _formTokenKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _tokenC = TextEditingController();

  late final Preferensi _pref;
  late final PenyimpananAman _aman;
  late bool _modeGelap;

  bool _memuat = true;
  bool _sedangSimpanProfil = false;
  bool _sedangSimpanToken = false;
  bool _sembunyikanInputToken = true;
  bool _tampilkanTokenTersimpan = false;

  String? _pesanError;
  String _gudangAktif = 'GD-BDG';
  String _namaTersimpan = 'Petugas';
  String? _tokenTersimpan;

  @override
  void initState() {
    super.initState();
    _pref = widget.preferensi ?? Preferensi();
    _aman = widget.penyimpananAman ?? const PenyimpananAman();
    _modeGelap = widget.modeGelap;
    _muatData();
  }

  @override
  void didUpdateWidget(covariant ProfilPengaturanPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.modeGelap != widget.modeGelap) {
      _modeGelap = widget.modeGelap;
    }
  }

  @override
  void dispose() {
    _namaC.dispose();
    _tokenC.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    setState(() {
      _memuat = true;
      _pesanError = null;
    });
    try {
      final nama = await _pref.ambilPetugas();
      final gudang = await _pref.ambilGudangTerakhir();
      final token = await _aman.ambilToken();
      if (!mounted) return;
      final namaEfektif = (nama == null || nama.trim().isEmpty)
          ? 'Petugas'
          : nama.trim();
      setState(() {
        _namaTersimpan = namaEfektif;
        _namaC.text = namaEfektif == 'Petugas' && nama == null
            ? ''
            : namaEfektif;
        _gudangAktif = gudang;
        _tokenTersimpan = (token == null || token.trim().isEmpty)
            ? null
            : token.trim();
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = 'Gagal memuat pengaturan lokal: $e';
        _memuat = false;
      });
    }
  }

  String _inisialNama(String nama) {
    final bersih = nama.trim();
    if (bersih.isEmpty) return 'P';
    final kata = bersih.split(RegExp(r'\s+'));
    if (kata.length == 1) {
      return kata.first.substring(0, 1).toUpperCase();
    }
    return (kata[0].substring(0, 1) + kata[1].substring(0, 1)).toUpperCase();
  }

  String _maskToken(String token) {
    if (_tampilkanTokenTersimpan) return token;
    final ekor = token.length > 4 ? token.substring(token.length - 4) : token;
    return '••••••••$ekor';
  }

  Future<void> _simpanProfil() async {
    if (!_formProfilKey.currentState!.validate()) return;
    setState(() => _sedangSimpanProfil = true);
    try {
      final namaBaru = _namaC.text.trim();
      await _pref.simpanPetugas(namaBaru);
      if (!mounted) return;
      setState(() {
        _namaTersimpan = namaBaru;
        _sedangSimpanProfil = false;
      });
      widget.onProfilDiubah?.call();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profil petugas "$namaBaru" disimpan')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangSimpanProfil = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan profil: $e')));
    }
  }

  Future<void> _simpanToken() async {
    if (!_formTokenKey.currentState!.validate()) return;
    setState(() => _sedangSimpanToken = true);
    try {
      final tokenBaru = _tokenC.text.trim();
      await _aman.simpanToken(tokenBaru);
      if (!mounted) return;
      setState(() {
        _tokenTersimpan = tokenBaru;
        _tampilkanTokenTersimpan = false;
        _tokenC.clear();
        _sedangSimpanToken = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Token sesi berhasil disimpan secara terenkripsi'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangSimpanToken = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan token: $e')));
    }
  }

  Future<void> _hapusToken() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Token Sesi'),
        content: const Text(
          'Token sesi terenkripsi akan dihapus dari perangkat ini. Lanjutkan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;

    setState(() => _sedangSimpanToken = true);
    try {
      await _aman.hapusToken();
      if (!mounted) return;
      setState(() {
        _tokenTersimpan = null;
        _tampilkanTokenTersimpan = false;
        _sedangSimpanToken = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Token sesi berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangSimpanToken = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus token: $e')));
    }
  }

  void _ubahTema(bool aktif) {
    setState(() => _modeGelap = aktif);
    widget.onUbahModeGelap?.call(aktif);
  }

  Widget _kartu({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: gelap ? const Color(0xFF111827) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: gelap ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaTeksUtama = gelap
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF0F172A);
    final warnaTeksSekunder = gelap
        ? const Color(0xFF94A3B8)
        : const Color(0xFF475569);
    final warnaAksen = gelap
        ? const Color(0xFF60A5FA)
        : const Color(0xFF1D4ED8);
    final warnaAksenLatar = gelap
        ? const Color(0xFF172554)
        : const Color(0xFFEFF6FF);

    final adaToken = _tokenTersimpan != null;
    final warnaStatusLatar = adaToken
        ? (gelap ? const Color(0xFF052E16) : const Color(0xFFF0FDF4))
        : (gelap ? const Color(0xFF1F2937) : const Color(0xFFF1F5F9));
    final warnaStatusTeks = adaToken
        ? (gelap ? const Color(0xFF86EFAC) : const Color(0xFF166534))
        : (gelap ? const Color(0xFFCBD5E1) : const Color(0xFF334155));
    final warnaStatusBorder = adaToken
        ? (gelap ? const Color(0xFF15803D) : const Color(0xFF86EFAC))
        : (gelap ? const Color(0xFF334155) : const Color(0xFFCBD5E1));

    final isHttps = PenyimpananAman.isApiBaseHttps;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _pesanError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: gelap
                          ? const Color(0xFFF87171)
                          : const Color(0xFFB91C1C),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _pesanError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: warnaTeksUtama),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _muatData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Muat Ulang'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _kartu(
                        context: context,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: warnaAksenLatar,
                              foregroundColor: warnaAksen,
                              child: Text(
                                _inisialNama(_namaTersimpan),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _namaTersimpan,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      color: warnaTeksUtama,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: warnaAksenLatar,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                        ),
                                        child: Text(
                                          _gudangAktif,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: warnaAksen,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        'Petugas Operasional',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: warnaTeksSekunder,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _kartu(
                        context: context,
                        child: Form(
                          key: _formProfilKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Identitas Petugas',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: warnaTeksUtama,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Nama ini disimpan di preferensi lokal dan ditampilkan pada sapaan Beranda.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: warnaTeksSekunder,
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const Key('field_nama_petugas'),
                                controller: _namaC,
                                textCapitalization: TextCapitalization.words,
                                decoration: const InputDecoration(
                                  labelText: 'Nama Petugas',
                                  hintText: 'Contoh: Dika Pratama',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.person_outline),
                                ),
                                validator: (v) {
                                  final bersih = v?.trim() ?? '';
                                  if (bersih.isEmpty) {
                                    return 'Nama petugas wajib diisi';
                                  }
                                  if (bersih.length < 2) {
                                    return 'Nama petugas minimal 2 karakter';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              Align(
                                alignment: Alignment.centerRight,
                                child: SizedBox(
                                  height: 48,
                                  child: FilledButton.icon(
                                    onPressed: _sedangSimpanProfil
                                        ? null
                                        : _simpanProfil,
                                    icon: _sedangSimpanProfil
                                        ? const SizedBox(
                                            width: 16,
                                            height: 16,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : const Icon(Icons.save_outlined),
                                    label: const Text('Simpan Profil'),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _kartu(
                        context: context,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            _modeGelap
                                ? Icons.dark_mode_outlined
                                : Icons.light_mode_outlined,
                            color: warnaAksen,
                          ),
                          title: Text(
                            'Mode Gelap',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: warnaTeksUtama,
                            ),
                          ),
                          subtitle: Text(
                            'Menyesuaikan tampilan terang atau gelap di seluruh aplikasi.',
                            style: TextStyle(
                              fontSize: 12,
                              color: warnaTeksSekunder,
                            ),
                          ),
                          value: _modeGelap,
                          onChanged: _ubahTema,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _kartu(
                        context: context,
                        child: Form(
                          key: _formTokenKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                alignment: WrapAlignment.spaceBetween,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    'Keamanan & Token Sesi',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: warnaTeksUtama,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: warnaStatusLatar,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: warnaStatusBorder,
                                      ),
                                    ),
                                    child: Text(
                                      adaToken
                                          ? 'Tersimpan & Terenkripsi'
                                          : 'Belum Ada Token Sesi',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: warnaStatusTeks,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Disimpan terenkripsi di perangkat, terpisah dari pengaturan biasa.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: warnaTeksSekunder,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Penyimpanan: flutter_secure_storage',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: warnaTeksSekunder,
                                ),
                              ),
                              if (adaToken) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: gelap
                                        ? const Color(0xFF0B1120)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: gelap
                                          ? const Color(0xFF1F2937)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.lock_outline,
                                        size: 18,
                                        color: warnaStatusTeks,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          _maskToken(_tokenTersimpan!),
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: warnaTeksUtama,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      IconButton(
                                        tooltip: _tampilkanTokenTersimpan
                                            ? 'Sembunyikan token'
                                            : 'Tampilkan token',
                                        onPressed: () => setState(
                                          () => _tampilkanTokenTersimpan =
                                              !_tampilkanTokenTersimpan,
                                        ),
                                        icon: Icon(
                                          _tampilkanTokenTersimpan
                                              ? Icons.visibility_off_outlined
                                              : Icons.visibility_outlined,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const Key('field_token_sesi'),
                                controller: _tokenC,
                                obscureText: _sembunyikanInputToken,
                                decoration: InputDecoration(
                                  labelText: 'Token Sesi Baru',
                                  hintText: 'Minimal 8 karakter',
                                  border: const OutlineInputBorder(),
                                  prefixIcon: const Icon(Icons.key_outlined),
                                  suffixIcon: IconButton(
                                    tooltip: _sembunyikanInputToken
                                        ? 'Tampilkan input'
                                        : 'Sembunyikan input',
                                    onPressed: () => setState(
                                      () => _sembunyikanInputToken =
                                          !_sembunyikanInputToken,
                                    ),
                                    icon: Icon(
                                      _sembunyikanInputToken
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (v) {
                                  final bersih = v?.trim() ?? '';
                                  if (bersih.isEmpty) {
                                    return 'Token sesi wajib diisi';
                                  }
                                  if (bersih.length < 8) {
                                    return 'Token sesi minimal 8 karakter';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                alignment: WrapAlignment.end,
                                children: [
                                  if (adaToken)
                                    SizedBox(
                                      height: 48,
                                      child: OutlinedButton.icon(
                                        onPressed: _sedangSimpanToken
                                            ? null
                                            : _hapusToken,
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: gelap
                                              ? const Color(0xFFF87171)
                                              : const Color(0xFFB91C1C),
                                          side: BorderSide(
                                            color: gelap
                                                ? const Color(0xFF7F1D1D)
                                                : const Color(0xFFFCA5A5),
                                          ),
                                        ),
                                        icon: const Icon(Icons.delete_outline),
                                        label: const Text('Hapus Token'),
                                      ),
                                    ),
                                  SizedBox(
                                    height: 48,
                                    child: FilledButton.icon(
                                      onPressed: _sedangSimpanToken
                                          ? null
                                          : _simpanToken,
                                      icon: const Icon(
                                        Icons.verified_user_outlined,
                                      ),
                                      label: const Text('Simpan Token'),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: Divider(
                                  height: 1,
                                  color: gelap
                                      ? const Color(0xFF1F2937)
                                      : const Color(0xFFE2E8F0),
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    isHttps
                                        ? Icons.https_outlined
                                        : Icons.warning_amber_outlined,
                                    size: 18,
                                    color: isHttps
                                        ? (gelap
                                              ? const Color(0xFF4ADE80)
                                              : const Color(0xFF15803D))
                                        : (gelap
                                              ? const Color(0xFFFBBF24)
                                              : const Color(0xFFB45309)),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Endpoint API Aktif',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: warnaTeksSekunder,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        SelectableText(
                                          PenyimpananAman.apiBase,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: warnaTeksUtama,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isHttps
                                              ? 'Koneksi HTTPS aktif'
                                              : 'Peringatan: alamat API belum memakai HTTPS',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: warnaTeksSekunder,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Konfigurasi: --dart-define=API_BASE',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: warnaTeksSekunder,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
