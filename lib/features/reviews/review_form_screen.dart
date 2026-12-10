import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/input_style.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/order_record.dart';
import '../../models/product_review.dart';
import '../account/auth_controller.dart';
import 'review_controller.dart';

const _labels = ['Kurang', 'Cukup', 'Baik', 'Bagus', 'Sangat bagus'];

/// Form ulasan untuk satu produk dari satu pesanan yang sudah selesai.
class ReviewFormScreen extends StatefulWidget {
  const ReviewFormScreen({super.key, required this.order, required this.line});

  final OrderRecord order;
  final OrderLine line;

  @override
  State<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends State<ReviewFormScreen> {
  final _comment = TextEditingController();
  int _stars = 0;
  bool _tried = false;
  bool _sending = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_sending) return;
    setState(() => _tried = true);
    final text = _comment.text.trim();
    if (_stars == 0 || text.length > 300) return;
    setState(() => _sending = true);

    final user = AuthController.instance.current;
    final err = await ReviewController.instance.add(
      ProductReview(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        productId: widget.line.productId,
        orderId: widget.order.id,
        userEmail: user?.email ?? '',
        userName: user?.name ?? 'Pembeli',
        stars: _stars,
        comment: text,
        date: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _sending = false);
    final messenger = ScaffoldMessenger.of(context);
    if (err == null) Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(err ?? 'Terima kasih atas ulasanmu')),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beri Ulasan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            widget.line.name,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bagaimana produk ini menurutmu?',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (var i = 1; i <= 5; i++)
                IconButton(
                  onPressed: () => setState(() => _stars = i),
                  padding: EdgeInsets.zero,
                  iconSize: 40,
                  icon: Icon(
                    i <= _stars
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: i <= _stars ? AppColors.warning : AppColors.border,
                  ),
                ),
            ],
          ),
          if (_stars > 0)
            Text(
              _labels[_stars - 1],
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          if (_tried && _stars == 0)
            const Text(
              'Pilih jumlah bintang dulu',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.danger,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 20),
          TextField(
            controller: _comment,
            minLines: 3,
            maxLines: 6,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: appInputDecoration(
              'Ceritakan pengalamanmu (boleh dikosongkan)',
              hint: 'Contoh: kompos matang, tidak bau, kemasan rapi',
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: PrimaryButton(
              label: 'Kirim Ulasan',
              icon: Icons.send_rounded,
              onPressed: _submit,
              loading: _sending,
            ),
          ),
        ),
      ),
    );
  }
}