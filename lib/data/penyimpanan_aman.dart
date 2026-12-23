import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Pengelola penyimpanan token sesi terenkripsi menggunakan flutter_secure_storage.
/// Mendukung konfigurasi alamat API melalui --dart-define=API_BASE=...
class PenyimpananAman {
  static const String kunciToken = 'token_sesi_petugas';
  static const String apiBase = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'https://jsonplaceholder.typicode.com',
  );

  static bool get isApiBaseHttps => apiBase.toLowerCase().startsWith('https://');

  final FlutterSecureStorage _storage;

  const PenyimpananAman({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: true),
          );

  Future<void> simpanToken(String token) async {
    final bersih = token.trim();
    if (bersih.isEmpty) {
      throw ArgumentError('Token sesi tidak boleh kosong.');
    }
    await _storage.write(key: kunciToken, value: bersih);
  }

  Future<String?> ambilToken() => _storage.read(key: kunciToken);

  Future<void> hapusToken() => _storage.delete(key: kunciToken);

  Future<bool> adaToken() async {
    final token = await ambilToken();
    return token != null && token.trim().isNotEmpty;
  }
}
