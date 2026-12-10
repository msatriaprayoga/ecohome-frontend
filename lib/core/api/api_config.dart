/// Alamat backend. Ganti saat build/run dengan:
///   flutter run -d chrome --web-port 8080 --dart-define=API_BASE=http://localhost:3000/api/v1
/// Emulator Android: http://10.0.2.2:3000/api/v1 · HP fisik: http://<IP-komputer>:3000/api/v1
class ApiConfig {
  ApiConfig._();

  static const base = String.fromEnvironment(
    'API_BASE',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  /// Alamat server tanpa /api/v1 (untuk gambar di /uploads).
  static String get host => base.replaceFirst(RegExp(r'/api/v1/?$'), '');

  /// "http://host/uploads/x.png" -> "/uploads/x.png" (bentuk yang disimpan server).
  static String? toRelative(String? url) {
    if (url == null || url.isEmpty) return null;
    return url.startsWith(host) ? url.substring(host.length) : url;
  }

  /// "/uploads/x.png" -> "http://host/uploads/x.png". URL penuh dibiarkan.
  static String? imageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$host$path';
  }
}
