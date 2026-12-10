import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/format.dart';
import '../../core/utils/id_format.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/order_record.dart';
import '../../navigation/app_navigation.dart';
import '../payment/payment_flow.dart';
import '../reviews/review_controller.dart';
import '../reviews/review_form_screen.dart';
import 'auth_controller.dart';
import 'order_controller.dart';

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final email = AuthController.instance.current?.email ?? '';

    return ListenableBuilder(
      listenable: OrderController.instance,
      builder: (context, _) {
        final orders = OrderController.instance.forUser(email);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Riwayat Transaksi'),
          ),
          body: orders.isEmpty
              ? EmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada transaksi',
                  message: 'Pesanan yang kamu buat akan muncul di sini.',
                  actionLabel: 'Mulai belanja',
                  onAction: () {
                    Navigator.of(context).popUntil((r) => r.isFirst);
                    mainTabIndex.value = 1;
                  },
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    for (final o in orders) ...[
                      _OrderCard(order: o),
                      const SizedBox(height: 12),
                    ],
                    const Text(
                      'Semua pesanan di sini simulasi untuk demo. Tidak ada pembayaran atau pengiriman sungguhan. Pesanan berkode CONTOH hanyalah data contoh.',
                      style: TextStyle(
                        fontSize: 11,
                        height: 1.4,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge(this.status);

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (status) {
      OrderStatus.menungguPembayaran => (
          const Color(0xFFB45309),
          const Color(0xFFFFF3CD),
        ),
      OrderStatus.diproses => (
          const Color(0xFF8D6E00),
          AppColors.warningSoft,
        ),
      OrderStatus.dikirim => (
          AppColors.primary,
          AppColors.primarySoft,
        ),
      OrderStatus.selesai => (
          Colors.white,
          AppColors.primary,
        ),
      _ => (
          Colors.grey.shade700,
          Colors.grey.shade100,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final OrderRecord order;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formatTanggal(order.date),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _StatusBadge(order.status),
            ],
          ),
          const Divider(height: 22),
          for (final l in order.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${l.qty} x ${formatRupiah(l.price)} • ${l.unit}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatRupiah(l.total),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (order.status == OrderStatus.selesai)
            ListenableBuilder(
              listenable: ReviewController.instance,
              builder: (context, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final l in order.lines)
                    if (ReviewController.instance
                        .hasReviewed(order.id, l.productId))
                      Text(
                        'Sudah diulas: ${l.name}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      )
                    else
                      TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ReviewFormScreen(order: order, line: l),
                          ),
                        ),
                        icon: const Icon(Icons.star_outline_rounded, size: 18),
                        label: Text('Beri ulasan: ${l.name}'),
                      ),
                ],
              ),
            ),
          const Divider(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ongkir ${formatRupiah(order.shipping)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                'Total ${formatRupiah(order.total)}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (order.courier != null || order.method != null) ...[
            const SizedBox(height: 8),
            Text(
              [
                if (order.courier != null) 'Kurir ${order.courier}',
                if (order.method != null) order.method!.label,
              ].join(' \u2022 '),
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (order.address != null) ...[
            const SizedBox(height: 4),
            Text(
              order.address!.summary,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (order.note != null) ...[
            const SizedBox(height: 4),
            Text(
              'Catatan: ${order.note}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (order.status == OrderStatus.menungguPembayaran) ...[
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Bayar sekarang',
              icon: Icons.lock_outline_rounded,
              onPressed: () => payOrder(
                navigator: Navigator.of(context),
                messenger: ScaffoldMessenger.of(context),
                order: order,
              ),
            ),
          ],
        ],
      ),
    );
  }
}