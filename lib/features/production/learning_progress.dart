import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../models/guide.dart';

/// Progres belajar. Perubahan langsung tampil (optimistis) lalu disinkronkan ke
/// backend (/learning-progress) di latar belakang. Konten panduan tetap di app.
class LearningProgress extends ChangeNotifier {
  LearningProgress._();
  static final LearningProgress instance = LearningProgress._();

  final Set<String> _checked = {};
  String? lastGuideId;

  String _key(Guide g, int step, int item) => '${g.id}:$step:$item';

  Future<void> load() async {
    try {
      final d = await ApiClient.instance.get('/learning-progress') as Map<String, dynamic>;
      _checked
        ..clear()
        ..addAll([for (final c in (d['checked'] as List)) (c as Map)['key'] as String]);
      lastGuideId = d['lastGuideId'] as String?;
      notifyListeners();
    } on ApiException catch (e) {
      debugPrint('Gagal memuat progres belajar: ${e.message}');
    }
  }

  void clear() {
    _checked.clear();
    lastGuideId = null;
    notifyListeners();
  }

  /// Kirim ke server tanpa menunggu. Gagal jaringan: tampilan lokal tetap, dan
  /// akan diselaraskan lagi dari server saat login berikutnya.
  void _sync(String guideId, int step, List<int> items, bool checked) {
    if (!ApiClient.instance.hasSession) return;
    unawaited(() async {
      try {
        await ApiClient.instance.send('PUT', '/learning-progress', body: {
          'guideId': guideId,
          'step': step,
          'items': items,
          'checked': checked,
        });
      } on ApiException catch (e) {
        debugPrint('Gagal menyimpan progres: ${e.message}');
      }
    }());
  }

  bool isChecked(Guide g, int step, int item) =>
      _checked.contains(_key(g, step, item));

  void toggle(Guide g, int step, int item) {
    final k = _key(g, step, item);
    if (!_checked.add(k)) _checked.remove(k);
    lastGuideId = g.id;
    _sync(g.id, step, [item], _checked.contains(k));
    notifyListeners();
  }

  void completeStep(Guide g, int step) {
    final all = [for (var i = 0; i < g.steps[step].checklist.length; i++) i];
    for (final i in all) {
      _checked.add(_key(g, step, i));
    }
    lastGuideId = g.id;
    _sync(g.id, step, all, true);
    notifyListeners();
  }

  int checkedInStep(Guide g, int step) {
    var n = 0;
    for (var i = 0; i < g.steps[step].checklist.length; i++) {
      if (isChecked(g, step, i)) n++;
    }
    return n;
  }

  bool isStepDone(Guide g, int step) =>
      checkedInStep(g, step) == g.steps[step].checklist.length;

  int stepsDone(Guide g) {
    var n = 0;
    for (var i = 0; i < g.steps.length; i++) {
      if (isStepDone(g, i)) n++;
    }
    return n;
  }

  int _totalItems(Guide g) =>
      g.steps.fold(0, (sum, s) => sum + s.checklist.length);

  int _checkedTotal(Guide g) {
    var n = 0;
    for (var i = 0; i < g.steps.length; i++) {
      n += checkedInStep(g, i);
    }
    return n;
  }

  /// 0.0 - 1.0, dihitung dari jumlah checklist yang dicentang.
  double progress(Guide g) {
    final total = _totalItems(g);
    return total == 0 ? 0 : _checkedTotal(g) / total;
  }

  bool started(Guide g) => _checkedTotal(g) > 0;
  bool isFinished(Guide g) => stepsDone(g) == g.steps.length;

  /// Tahap pertama yang belum selesai (atau tahap terakhir kalau semua selesai).
  int nextStepIndex(Guide g) {
    for (var i = 0; i < g.steps.length; i++) {
      if (!isStepDone(g, i)) return i;
    }
    return g.steps.length - 1;
  }
}