import 'kompos_check.dart';

/// Versi untuk web: pemeriksaan tidak tersedia, jadi selalu mengembalikan null
/// (pemanggil menganggap null sebagai "lolos").
class KomposDetector {
  KomposDetector._();
  static final KomposDetector instance = KomposDetector._();

  Future<KomposCheck?> check(String imagePath) async => null;
}
