import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../models/seller_order.dart';

/// Pesanan masuk untuk penjual, dari backend (GET /seller/orders). Pesanan
/// pembeli muncul di sini otomatis setelah dibayar (atau langsung untuk COD).
class SellerOrderController extends ChangeNotifier {
  SellerOrderController._();

  static final SellerOrderController instance = SellerOrderController._();

  List<SellerOrder> _orders = [];

  /// Terbaru di atas. Server sudah hanya mengirim pesanan milik penjual yang login.
  List<SellerOrder> forSeller(String email) {
    final result = [..._orders];
    result.sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  SellerOrder? byId(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Future<void> load() async {
    try {
      final data = await ApiClient.instance.get('/seller/orders') as List;
      _orders = [
        for (final o in data) SellerOrder.fromJson(o as Map<String, dynamic>),
      ];
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('Gagal memuat pesanan penjual: ${e.message}');
    }
  }

  void clear() {
    _orders = [];
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil. Server memvalidasi
  /// urutan status (baru > diproses > dikirim > selesai; batal hanya sebelum dikirim).
  Future<String?> updateStatus(String id, SellerOrderStatus status) async {
    try {
      final d = await ApiClient.instance.send(
        'PATCH',
        '/seller/orders/$id/status',
        body: {'status': status.name},
      );
      final updated = SellerOrder.fromJson(d as Map<String, dynamic>);
      final i = _orders.indexWhere((o) => o.id == id);
      if (i >= 0) _orders[i] = updated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
