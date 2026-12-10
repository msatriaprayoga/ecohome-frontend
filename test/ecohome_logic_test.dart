import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecohome/features/cart/cart_controller.dart';
import 'package:ecohome/features/reviews/review_controller.dart';
import 'package:ecohome/models/product.dart';
import 'package:ecohome/models/product_review.dart';
import 'package:ecohome/models/seller_application.dart';

// Catatan: stok, pembagian pesanan per penjual, dan rata-rata rating dihitung
// di server (lihat test/e2e.js di backend). Di sini hanya logika yang tidak
// butuh jaringan.

const _p = Product(
  id: 'p1',
  name: 'Kompos Organik Premium',
  category: 'Kompos',
  price: 45000,
  unit: 'karung 5 kg',
  rating: 4.8,
  reviews: 126,
  stock: 3,
  seller: 'Mitra Demo',
  location: 'Kab. Tegal',
  description: 'Kompos matang.',
  icon: Icons.grass_rounded,
);

ProductReview _review(String orderId, String productId, int stars) =>
    ProductReview(
      id: '$orderId-$productId',
      productId: productId,
      orderId: orderId,
      userEmail: '',
      userName: 'Ayu',
      stars: stars,
      comment: '',
      date: DateTime(2026, 1, 1),
    );

void main() {
  group('Keranjang', () {
    setUp(() => CartController.instance.clear());

    test('subtotal sama dengan harga x jumlah', () {
      CartController.instance.add(_p, qty: 2);
      expect(CartController.instance.subtotal, _p.price * 2);
      expect(CartController.instance.totalItems, 2);
    });

    test('jumlah dibatasi stok', () {
      final ok = CartController.instance.add(_p, qty: 10);
      expect(ok, isFalse);
      expect(CartController.instance.totalItems, _p.stock);
    });

    test('clear mengosongkan keranjang', () {
      CartController.instance.add(_p);
      CartController.instance.clear();
      expect(CartController.instance.isEmpty, isTrue);
    });
  });

  group('Ulasan', () {
    test('bintang di luar 1 sampai 5 ditolak tanpa menghubungi server', () async {
      expect(await ReviewController.instance.add(_review('o-3', 'p1', 0)), isNotNull);
      expect(await ReviewController.instance.add(_review('o-3', 'p1', 6)), isNotNull);
    });

    test('belum ada ulasan di awal', () {
      expect(ReviewController.instance.hasReviewed('o-9', 'p1'), isFalse);
      expect(ReviewController.instance.forProduct('p1'), isEmpty);
    });

    test('fromJson membaca bentuk respons server', () {
      final r = ProductReview.fromJson({
        'id': 'rv1',
        'productId': 'p1',
        'orderId': 'o-1',
        'authorName': 'Denta A.',
        'rating': 5,
        'comment': 'Mantap',
        'date': '2026-11-01T03:00:00.000Z',
      });
      expect(r.stars, 5);
      expect(r.userName, 'Denta A.');
      expect(r.userEmail, isEmpty);
    });
  });

  group('Model dari server', () {
    test('produk', () {
      final p = Product.fromJson({
        'id': 'p9',
        'name': 'Kompos',
        'category': 'Kompos',
        'price': 1000,
        'unit': 'kg',
        'rating': 4.5,
        'reviews': 2,
        'stock': 7,
        'seller': 'Toko',
        'location': 'Semarang',
        'description': 'x',
        'imageUrl': null,
        'ownerEmail': null,
        'isActive': true,
      });
      expect(p.isListed, isTrue);
      expect(p.icon, Icons.grass_rounded);
    });

    test('pengajuan penjual: jenis penjual dan foto', () {
      final a = SellerApplication.fromJson({
        'email': 'a@b.co',
        'storeName': 'Toko',
        'productTypes': ['Kompos'],
        'source': 'Produksi sendiri',
        'city': 'Semarang',
        'address': 'Jl. Mawar 1',
        'phone': '081234567890',
        'description': 'Kompos dari sisa dapur',
        'submittedAt': '2026-11-01T03:00:00.000Z',
        'status': 'menunggu',
        'sellerType': 'kelompok',
        'photoUrls': ['/uploads/a.png'],
      });
      expect(a.sellerType, SellerType.kelompok);
      expect(a.photoPaths.single, endsWith('/uploads/a.png'));
    });

    test('pengajuan lama tanpa sellerType dianggap rumahan', () {
      final a = SellerApplication.fromJson({
        'storeName': 'Toko',
        'productTypes': ['Kompos'],
        'source': 'Produksi sendiri',
        'city': 'Semarang',
        'address': 'Jl. Mawar 1',
        'phone': '081234567890',
        'description': 'Kompos dari sisa dapur',
        'submittedAt': '2026-11-01T03:00:00.000Z',
        'status': 'menunggu',
      });
      expect(a.sellerType, SellerType.rumahan);
      expect(a.photoPaths, isEmpty);
    });
  });
}
