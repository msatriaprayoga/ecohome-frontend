import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../models/order_record.dart';

/// Riwayat pesanan dari backend. Status pesanan dibuat dan diubah di SERVER
/// (pembayaran, penjual); app hanya membaca dan menampilkan.
class OrderController extends ChangeNotifier {
  OrderController._();

  static final OrderController instance = OrderController._();

  List<OrderRecord> _orders = [];

  /// Terbaru di atas.
  List<OrderRecord> forUser(String email) {
    final list = _orders.where((o) => o.ownerEmail == email).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  OrderRecord? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Muat ulang dari server. Gagal jaringan: data lama dipertahankan.
  Future<void> load() async {
    try {
      final data = await ApiClient.instance.get('/orders') as List;
      _orders = [
        for (final o in data) OrderRecord.fromJson(o as Map<String, dynamic>),
      ];
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('Gagal memuat pesanan: ${e.message}');
    }
  }

  void clear() {
    _orders = [];
    notifyListeners();
  }

  /// Checkout. Hanya productId + qty yang dikirim; harga dan ongkir dihitung
  /// server. Melempar [ApiException] (mis. stok tidak cukup).
  Future<OrderRecord> create({
    required List<({String productId, int qty})> items,
    required String courier,
    required PaymentMethod method,
    required String recipient,
    required String phone,
    String address = '',
    String city = '',
    String? note,
  }) async {
    final d = await ApiClient.instance.post('/orders', body: {
      'items': [
        for (final i in items) {'productId': i.productId, 'qty': i.qty},
      ],
      'courier': courier,
      'method': method.name,
      'recipient': recipient,
      'phone': phone,
      if (address.isNotEmpty) 'address': address,
      if (city.isNotEmpty) 'city': city,
      if (note != null && note.isNotEmpty) 'note': note,
    });
    final order = OrderRecord.fromJson(d as Map<String, dynamic>);
    _orders = [order, ..._orders];
    notifyListeners();
    return order;
  }

  /// Batalkan pesanan yang masih menunggu pembayaran (atau COD yang belum diproses).
  Future<String?> cancel(String id) async {
    try {
      await ApiClient.instance.post('/orders/$id/cancel');
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
