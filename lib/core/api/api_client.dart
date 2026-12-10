import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_config.dart';

/// Galat dari server atau jaringan. [message] berbahasa Indonesia dan aman
/// ditampilkan langsung ke pengguna.
class ApiException implements Exception {
  ApiException(this.status, this.message);

  /// 0 = tidak bisa terhubung ke server.
  final int status;
  final String message;

  @override
  String toString() => message;
}

/// Klien HTTP tunggal: menyimpan token, menambah header Authorization, dan
/// me-refresh access token otomatis saat server menjawab 401.
///
/// Catatan keamanan: token disimpan di SharedPreferences agar jalan di semua
/// platform (termasuk web). Sebelum rilis ke Play Store/App Store, pindahkan
/// ke flutter_secure_storage.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  static const _kAccess = 'eh_access';
  static const _kRefresh = 'eh_refresh';

  String? _access;
  String? _refresh;
  Future<bool>? _refreshing;

  bool get hasSession => _refresh != null;

  Future<void> restore() async {
    final p = await SharedPreferences.getInstance();
    _access = p.getString(_kAccess);
    _refresh = p.getString(_kRefresh);
  }

  Future<void> saveTokens(String access, String refresh) async {
    _access = access;
    _refresh = refresh;
    final p = await SharedPreferences.getInstance();
    await p.setString(_kAccess, access);
    await p.setString(_kRefresh, refresh);
  }

  Future<void> clear() async {
    _access = null;
    _refresh = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_kAccess);
    await p.remove(_kRefresh);
  }

  Future<dynamic> get(String path) => send('GET', path);
  Future<dynamic> post(String path, {Object? body}) =>
      send('POST', path, body: body);

  /// Mengembalikan JSON hasil decode (Map/List) atau null untuk 204.
  Future<dynamic> send(
    String method,
    String path, {
    Object? body,
    bool retry = true,
  }) async {
    final req = http.Request(method, Uri.parse('${ApiConfig.base}$path'));
    req.headers['Accept'] = 'application/json';
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }
    if (_access != null) req.headers['Authorization'] = 'Bearer $_access';

    http.Response res;
    try {
      res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 20)),
      );
    } on TimeoutException {
      throw ApiException(0, 'Server tidak merespons, coba lagi');
    } catch (_) {
      throw ApiException(0, 'Tidak dapat terhubung ke server');
    }

    if (res.statusCode == 401 && retry && _refresh != null) {
      if (await _refreshTokens()) {
        return send(method, path, body: body, retry: false);
      }
    }

    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(res.body);
      } catch (_) {
        data = null;
      }
    }
    if (res.statusCode >= 400) {
      final m = data is Map ? data['message'] : null;
      final text = m is List ? m.join('\n') : (m ?? 'Terjadi kesalahan').toString();
      throw ApiException(res.statusCode, text);
    }
    return data;
  }

  /// Unggah gambar (JPG/PNG/WebP, maks 5 MB). Memakai bytes, jadi jalan di web
  /// maupun HP. Mengembalikan path seperti "/uploads/xxx.png".
  Future<String> uploadImage(List<int> bytes, String filename, {bool retry = true}) async {
    final req = http.MultipartRequest('POST', Uri.parse('${ApiConfig.base}/uploads/images'));
    if (_access != null) req.headers['Authorization'] = 'Bearer $_access';
    req.files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));

    http.Response res;
    try {
      res = await http.Response.fromStream(
        await req.send().timeout(const Duration(seconds: 60)),
      );
    } catch (_) {
      throw ApiException(0, 'Gagal mengunggah gambar, periksa koneksi');
    }
    if (res.statusCode == 401 && retry && _refresh != null && await _refreshTokens()) {
      return uploadImage(bytes, filename, retry: false);
    }
    dynamic data;
    try {
      data = jsonDecode(res.body);
    } catch (_) {}
    if (res.statusCode >= 400) {
      final m = data is Map ? data['message'] : null;
      throw ApiException(res.statusCode, (m is List ? m.join('\n') : (m ?? 'Gagal mengunggah gambar')).toString());
    }
    return (data as Map)['url'] as String;
  }

  /// Satu refresh pada satu waktu, walau banyak request gagal 401 bersamaan.
  Future<bool> _refreshTokens() => _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<bool> _doRefresh() async {
    try {
      final res = await http.post(
        Uri.parse('${ApiConfig.base}/auth/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refreshToken': _refresh}),
      );
      if (res.statusCode != 200) {
        await clear();
        return false;
      }
      final d = jsonDecode(res.body) as Map<String, dynamic>;
      await saveTokens(d['accessToken'] as String, d['refreshToken'] as String);
      return true;
    } catch (_) {
      return false; // jaringan putus: pertahankan sesi, coba lagi nanti
    }
  }
}
