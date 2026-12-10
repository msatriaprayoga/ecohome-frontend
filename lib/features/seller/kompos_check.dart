/// Di bawah angka ini foto dianggap bukan kompos. Naikkan kalau terlalu longgar,
/// turunkan kalau foto kompos asli sering ditolak.
const double komposThreshold = 0.5;

/// Hasil pemeriksaan sebuah foto.
class KomposCheck {
  const KomposCheck(this.score);

  /// Peluang foto ini kompos, 0.0 sampai 1.0.
  final double score;

  bool get isKompos => score >= komposThreshold;
}
