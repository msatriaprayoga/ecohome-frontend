import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../models/app_feedback.dart';

/// Feedback aplikasi, dikirim ke backend (POST /feedback). Tamu (belum login)
/// juga boleh mengirim. Tangkapan layar belum ikut terkirim.
class FeedbackController extends ChangeNotifier {
  FeedbackController._();

  static final FeedbackController instance = FeedbackController._();

  List<AppFeedback> _items = [];

  /// Feedback milik [email], yang terbaru di urutan pertama.
  List<AppFeedback> mine(String email) =>
      _items.where((item) => item.email == email).toList(growable: false);

  String newId() => 'fb-${DateTime.now().microsecondsSinceEpoch}';

  Future<void> load() async {
    try {
      final data = await ApiClient.instance.get('/feedback/mine') as List;
      _items = [
        for (final f in data) AppFeedback.fromJson(f as Map<String, dynamic>),
      ];
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('Gagal memuat feedback: ${e.message}');
    }
  }

  void clear() {
    _items = [];
    notifyListeners();
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> submit(AppFeedback feedback) async {
    try {
      final d = await ApiClient.instance.post('/feedback', body: {
        'rating': feedback.rating,
        'category': feedback.category.name,
        'message': feedback.message,
      });
      if (ApiClient.instance.hasSession) {
        _items = [AppFeedback.fromJson(d as Map<String, dynamic>), ..._items];
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
