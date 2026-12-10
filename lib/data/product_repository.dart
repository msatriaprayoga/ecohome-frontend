import 'package:flutter/foundation.dart';
import '../features/account/auth_controller.dart';
import '../models/product.dart';
import '../core/api/api_client.dart';

/// Daftar produk marketplace, dimuat dari backend (GET /products).
/// Untuk penjual, produk miliknya (termasuk nonaktif/stok 0) ikut dimuat.

class ProductRepository extends ChangeNotifier {
  ProductRepository._();

  static final ProductRepository instance = ProductRepository._();

  List<Product> _items = [];

  /// Muat ulang dari server. Gagal jaringan: daftar lama dipertahankan.
  Future<void> load() async {
    try {
      final pub = await ApiClient.instance.get('/products?limit=100');
      final byId = <String, Product>{
        for (final p in (pub['items'] as List))
          (p['id'] as String): Product.fromJson(p as Map<String, dynamic>),
      };
      if (AuthController.instance.isSeller) {
        final mine = await ApiClient.instance.get('/seller/products') as List;
        for (final p in mine) {
          byId[p['id'] as String] = Product.fromJson(p as Map<String, dynamic>);
        }
      }
      _items = byId.values.toList();
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('Gagal memuat produk: ${e.message}');
    }
  }

  /// Yang tampil di marketplace: aktif dan stok > 0.
  List<Product> get visible => _items.where((p) => p.isListed).toList();

  List<Product> get featured => visible.take(6).toList();

  List<Product> ownedBy(String email) =>
      _items.where((p) => p.ownerEmail == email).toList();

  Product? byId(String id) {
    for (final p in _items) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Tambah (id null) atau ubah produk milik penjual di server.
  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> saveSeller({
    String? id,
    required String name,
    required String category,
    required int price,
    required String unit,
    required int stock,
    required String location,
    required String description,
    String? imageUrl,
  }) async {
    try {
      final body = {
        'name': name,
        'category': category,
        'price': price,
        'unit': unit,
        'stock': stock,
        'location': location,
        'description': description,
        'imageUrl': imageUrl,
      };
      final d = await ApiClient.instance.send(
        id == null ? 'POST' : 'PATCH',
        id == null ? '/seller/products' : '/seller/products/$id',
        body: body,
      );
      _put(Product.fromJson(d as Map<String, dynamic>));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> setActive(String id, bool active) async {
    try {
      final d = await ApiClient.instance
          .send('PATCH', '/seller/products/$id/active', body: {'isActive': active});
      _put(Product.fromJson(d as Map<String, dynamic>));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> setStock(String id, int stock) async {
    try {
      final d = await ApiClient.instance
          .send('PATCH', '/seller/products/$id/stock', body: {'stock': stock < 0 ? 0 : stock});
      _put(Product.fromJson(d as Map<String, dynamic>));
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> remove(String id) async {
    try {
      await ApiClient.instance.send('DELETE', '/seller/products/$id');
      _items = _items.where((p) => p.id != id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  void _put(Product p) {
    final i = _items.indexWhere((e) => e.id == p.id);
    _items = [..._items];
    if (i >= 0) {
      _items[i] = p;
    } else {
      _items.add(p);
    }
    notifyListeners();
  }

  /// Memperbarui rating rata-rata dan jumlah ulasan setelah ada ulasan baru.
  void applyReview(String productId, int stars) {
    final i = _items.indexWhere((e) => e.id == productId);
    if (i < 0) return;
    final p = _items[i];
    final n = p.reviews + 1;
    final avg = (p.rating * p.reviews + stars) / n;
    _items[i] = p.copyWith(rating: avg, reviews: n);
    notifyListeners();
  }
}