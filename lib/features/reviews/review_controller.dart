import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../data/product_repository.dart';
import '../../models/product_review.dart';

/// Ulasan produk dari server. Ulasan per produk dimuat saat halaman detail
/// dibuka; daftar "sudah diulas" (pesanan + produk) dimuat saat masuk.
/// Rating rata-rata dihitung server, lalu produk dimuat ulang.
class ReviewController extends ChangeNotifier {
  ReviewController._();
  static final ReviewController instance = ReviewController._();

  final Map<String, List<ProductReview>> _byProduct = {};
  final Set<String> _reviewed = {}; // "orderId|productId"

  /// Ulasan satu produk, terbaru di atas (dari cache; panggil [loadProduct]).
  List<ProductReview> forProduct(String productId) =>
      _byProduct[productId] ?? const [];

  bool hasReviewed(String orderId, String productId) =>
      _reviewed.contains('$orderId|$productId');

  Future<void> loadProduct(String productId) async {
    try {
      final d = await ApiClient.instance.get('/products/$productId/reviews');
      _byProduct[productId] = [
        for (final r in d as List) ProductReview.fromJson(r as Map<String, dynamic>),
      ];
      notifyListeners();
    } on ApiException catch (_) {}
  }

  /// Ulasan yang sudah ditulis pengguna ini (untuk menyembunyikan tombol "Beri ulasan").
  Future<void> loadMine() async {
    try {
      final d = await ApiClient.instance.get('/reviews/mine');
      _reviewed
        ..clear()
        ..addAll([
          for (final r in d as List) '${r['orderId']}|${r['productId']}',
        ]);
      notifyListeners();
    } on ApiException catch (_) {}
  }

  void clear() {
    _byProduct.clear();
    _reviewed.clear();
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> add(ProductReview review) async {
    if (review.stars < 1 || review.stars > 5) return 'Pilih jumlah bintang';
    if (hasReviewed(review.orderId, review.productId)) {
      return 'Produk ini sudah kamu ulas';
    }
    try {
      await ApiClient.instance.post(
        '/products/${review.productId}/reviews',
        body: {
          'orderId': review.orderId,
          'rating': review.stars,
          'comment': review.comment,
        },
      );
    } on ApiException catch (e) {
      return e.message;
    }
    _reviewed.add('${review.orderId}|${review.productId}');
    notifyListeners();
    await loadProduct(review.productId);
    await ProductRepository.instance.load(); // rating baru dari server
    return null;
  }
}
