import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../models/production_record.dart';

/// Catatan produksi per pengguna, dari backend (/production-logs).
///
/// Foto catatan belum diunggah: server hanya menyimpan penanda "ada foto".
class ProductionLogController extends ChangeNotifier {
  ProductionLogController._();
  static final ProductionLogController instance = ProductionLogController._();

  List<ProductionRecord> _items = [];

  /// Terbaru di atas.
  List<ProductionRecord> get items {
    final list = [..._items];
    list.sort((a, b) => b.startDate.compareTo(a.startDate));
    return list;
  }

  int countOf(ProductionStatus s) => _items.where((e) => e.status == s).length;

  double get totalInputKg => _items.fold(0.0, (sum, e) => sum + e.inputKg);

  double get totalYieldKg => _items
      .where((e) => e.status == ProductionStatus.selesai)
      .fold(0.0, (sum, e) => sum + (e.yieldKg ?? 0));

  /// Id sementara untuk catatan baru. Id sebenarnya dibuat server.
  String newId() => 'baru-${DateTime.now().microsecondsSinceEpoch}';

  Future<void> load() async {
    try {
      final data = await ApiClient.instance.get('/production-logs') as List;
      _items = [
        for (final r in data) ProductionRecord.fromJson(r as Map<String, dynamic>),
      ];
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('Gagal memuat catatan produksi: ${e.message}');
    }
  }

  void clear() {
    _items = [];
    notifyListeners();
  }

  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Tambah baru, atau perbarui kalau id sudah ada di daftar.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> save(ProductionRecord r) async {
    final exists = _items.any((e) => e.id == r.id);
    try {
      final d = await ApiClient.instance.send(
        exists ? 'PATCH' : 'POST',
        exists ? '/production-logs/${r.id}' : '/production-logs',
        body: {
          'type': r.type.name,
          'startDate': _date(r.startDate),
          'material': r.material,
          'inputKg': r.inputKg,
          'cost': r.cost,
          'notes': r.notes,
          'photoUrl': r.hasPhoto ? 'foto-lokal' : null, // penanda, foto belum diunggah
          'yieldKg': r.yieldKg,
          'status': r.status.name,
        },
      );
      final saved = ProductionRecord.fromJson(d as Map<String, dynamic>);
      _items = [
        for (final e in _items)
          if (e.id != r.id) e,
        saved,
      ];
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> remove(String id) async {
    try {
      await ApiClient.instance.send('DELETE', '/production-logs/$id');
      _items = _items.where((e) => e.id != id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
