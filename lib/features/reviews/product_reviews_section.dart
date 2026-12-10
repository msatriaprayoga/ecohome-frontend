import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/id_format.dart';
import '../../core/widgets/app_card.dart';
import 'review_controller.dart';

/// Daftar ulasan di halaman detail produk. Dimuat dari server saat dibuka.
class ProductReviewsSection extends StatefulWidget {
  const ProductReviewsSection({super.key, required this.productId});

  final String productId;

  @override
  State<ProductReviewsSection> createState() => _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends State<ProductReviewsSection> {
  String get productId => widget.productId;

  @override
  void initState() {
    super.initState();
    ReviewController.instance.loadProduct(productId);
  }

  @override
  void didUpdateWidget(covariant ProductReviewsSection old) {
    super.didUpdateWidget(old);
    if (old.productId != productId) {
      ReviewController.instance.loadProduct(productId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ReviewController.instance,
      builder: (context, _) {
        final list = ReviewController.instance.forProduct(productId);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ulasan pembeli',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            if (list.isEmpty)
              const Text(
                'Belum ada ulasan tertulis. Ulasan bisa ditulis dari Riwayat Transaksi setelah pesanan selesai.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              )
            else
              for (final r in list.take(5))
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.userName,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            for (var i = 1; i <= 5; i++)
                              Icon(
                                i <= r.stars
                                    ? Icons.star_rounded
                                    : Icons.star_border_rounded,
                                size: 16,
                                color: i <= r.stars
                                    ? AppColors.warning
                                    : AppColors.border,
                              ),
                          ],
                        ),
                        if (r.comment.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            r.comment,
                            style: const TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Text(
                          formatTanggal(r.date),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}