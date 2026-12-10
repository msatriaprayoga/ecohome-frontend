/// Ulasan pembeli untuk satu produk dari satu pesanan.
class ProductReview {
  const ProductReview({
    required this.id,
    required this.productId,
    required this.orderId,
    required this.userEmail,
    required this.userName,
    required this.stars,
    required this.comment,
    required this.date,
  });

  final String id;
  final String productId;
  final String orderId;
  final String userEmail;
  final String userName;
  final int stars; // 1..5
  final String comment; // boleh kosong
  final DateTime date;

  /// Dari API. Server hanya mengirim nama yang disamarkan ("Denta A."),
  /// email pembeli tidak pernah dikirim ke pengguna lain.
  factory ProductReview.fromJson(Map<String, dynamic> j) => ProductReview(
        id: j['id'] as String,
        productId: j['productId'] as String,
        orderId: (j['orderId'] as String?) ?? '',
        userEmail: '',
        userName: (j['authorName'] as String?) ?? 'Pengguna',
        stars: (j['rating'] as num).toInt(),
        comment: (j['comment'] as String?) ?? '',
        date: DateTime.parse(j['date'] as String).toLocal(),
      );
}