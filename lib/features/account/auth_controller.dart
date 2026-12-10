import 'package:flutter/foundation.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../../data/product_repository.dart';
import '../reviews/review_controller.dart';
import '../../models/seller_application.dart';
import '../feedback/feedback_controller.dart';
import '../production/learning_progress.dart';
import '../production_log/production_log_controller.dart';
import '../seller/seller_order_controller.dart';
import '../../models/user_account.dart';
import '../cart/cart_controller.dart';
import 'order_controller.dart';

/// Autentikasi lewat backend (JWT). Kata sandi tidak disimpan di app.
///
/// Pengajuan penjual juga lewat backend; keputusannya dibuat admin di server.
class AuthController extends ChangeNotifier {
  AuthController._();

  static final AuthController instance = AuthController._();

  // Hanya untuk tombol "isi akun demo" di layar login. Akun ini ada di server
  // bila backend di-seed dengan SEED_DEMO_DATA=true. Hapus sebelum rilis.
  static const demoBuyerEmail = 'demo@ecohome.id';
  static const demoBuyerPassword = 'demo1234';
  static const demoSellerEmail = 'mitra@ecohome.id';
  static const demoSellerPassword = 'mitra1234';

  final Map<String, SellerApplication> _applications = {};
  UserAccount? _current;

  UserAccount? get current => _current;
  bool get isLoggedIn => _current != null;
  bool get isSeller => _current?.role == UserRole.penjual;

  SellerApplication? applicationOf(String email) => _applications[email];

  /// Dipanggil sekali saat app dibuka: pulihkan sesi dari token tersimpan.
  Future<void> restore() async {
    await ApiClient.instance.restore();
    if (!ApiClient.instance.hasSession) return;
    try {
      final me = await ApiClient.instance.get('/auth/me');
      _current = UserAccount.fromJson(me as Map<String, dynamic>);
      notifyListeners();
      await _loadUserData();
    } on ApiException catch (e) {
      // 401 berarti sesi sudah tidak berlaku. Gangguan jaringan: biarkan, pengguna cukup masuk lagi.
      if (e.status == 401) await ApiClient.instance.clear();
    }
  }

  Future<void> _loadUserData() async {
    await Future.wait([
      OrderController.instance.load(),
      ProductRepository.instance.load(),
      ProductionLogController.instance.load(),
      ReviewController.instance.loadMine(),
      FeedbackController.instance.load(),
      LearningProgress.instance.load(),
      if (isSeller) SellerOrderController.instance.load() else loadApplication(),
    ]);
  }

  /// Muat ulang profil dari server (mis. peran berubah setelah disetujui admin).
  Future<void> refreshUser() async {
    try {
      final me = await ApiClient.instance.get('/auth/me');
      final wasSeller = isSeller;
      _current = UserAccount.fromJson(me as Map<String, dynamic>);
      notifyListeners();
      if (isSeller && !wasSeller) await _loadUserData();
    } on ApiException catch (_) {}
  }

  Future<void> loadApplication() async {
    final cur = _current;
    if (cur == null) return;
    try {
      final d = await ApiClient.instance.get('/seller-applications/me');
      if (d is Map<String, dynamic>) {
        _applications[cur.email] = SellerApplication.fromJson({...d, 'email': cur.email});
      } else {
        _applications.remove(cur.email);
      }
      notifyListeners();
    } on ApiException catch (_) {}
  }

  Future<String?> _authenticate(String path, Map<String, dynamic> body) async {
    try {
      final d = await ApiClient.instance.post(path, body: body) as Map<String, dynamic>;
      await ApiClient.instance.saveTokens(
        d['accessToken'] as String,
        d['refreshToken'] as String,
      );
      _current = UserAccount.fromJson(d['user'] as Map<String, dynamic>);
      notifyListeners();
      await _loadUserData();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> login(String email, String password) => _authenticate(
        '/auth/login',
        {'email': email.trim().toLowerCase(), 'password': password},
      );

  /// Semua akun baru adalah Pembeli. Untuk menjadi penjual, ajukan lewat
  /// formulir. Mengembalikan pesan error, atau null kalau berhasil (langsung masuk).
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
  }) =>
      _authenticate('/auth/register', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        if (phone.trim().isNotEmpty) 'phone': phone.trim(),
      });

  Future<void> logout() async {
    CartController.instance.clear();
    OrderController.instance.clear();
    SellerOrderController.instance.clear();
    ProductionLogController.instance.clear();
    FeedbackController.instance.clear();
    LearningProgress.instance.clear();
    ReviewController.instance.clear();
    _applications.clear();
    await ApiClient.instance.clear();
    _current = null;
    notifyListeners();
    await ProductRepository.instance.load(); // kembali ke daftar publik
  }

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (_current == null) return 'Masuk dulu';
    try {
      final d = await ApiClient.instance.send('PATCH', '/auth/me', body: {
        'name': name.trim(),
        if (phone.trim().isNotEmpty) 'phone': phone.trim(),
        'address': address.trim(),
      });
      _current = UserAccount.fromJson(d as Map<String, dynamic>);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ---- Pengajuan penjual ----

  /// Mengembalikan pesan error, atau null kalau berhasil.
  Future<String?> submitSellerApplication(SellerApplication a) async {
    final cur = _current;
    if (cur == null) return 'Masuk dulu untuk mengajukan';
    try {
      final d = await ApiClient.instance.post('/seller-applications', body: {
        'storeName': a.storeName,
        'productTypes': a.productTypes,
        'source': a.source,
        'city': a.city,
        'address': a.address,
        'phone': a.phone,
        'description': a.description,
        'sellerType': a.sellerType.name,
        'photoUrls': [for (final u in a.photoPaths) ApiConfig.toRelative(u)],
      });
      _applications[cur.email] =
          SellerApplication.fromJson({...(d as Map<String, dynamic>), 'email': cur.email});
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  /// Periksa keputusan admin: muat ulang pengajuan dan peran akun.
  Future<void> refreshApplicationStatus() async {
    await loadApplication();
    await refreshUser();
  }
}
