import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import '../../core/widgets/app_image.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/input_style.dart';
import '../../core/utils/id_format.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/primary_button.dart';
import '../../models/seller_application.dart';
import '../../models/user_account.dart';
import '../seller/seller_dashboard_screen.dart';
import 'auth_controller.dart';

const _sources = ['Produksi sendiri', 'Kelompok / bank sampah', 'Reseller'];
const _maxPhotos = 3;

class SellerApplicationScreen extends StatefulWidget {
  const SellerApplicationScreen({super.key});

  @override
  State<SellerApplicationScreen> createState() =>
      _SellerApplicationScreenState();
}

class _SellerApplicationScreenState extends State<SellerApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _store = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _desc = TextEditingController();

  String _source = _sources.first;
  SellerType _type = SellerType.rumahan;
  final List<String> _photos = []; // URL server (lama) atau path lokal (baru)
  final Map<String, XFile> _newFiles = {}; // path lokal -> berkas yang belum diunggah
  bool _a1 = false;
  bool _a2 = false;
  bool _a3 = false;
  bool _submitted = false; // true setelah tombol kirim ditekan sekali
  bool _reapply = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    AuthController.instance.loadApplication(); // status terbaru dari server
    final user = AuthController.instance.current;
    if (user != null) {
      _phone.text = user.phone;
      final prev = AuthController.instance.applicationOf(user.email);
      if (prev != null) {
        _store.text = prev.storeName;
        _city.text = prev.city;
        _address.text = prev.address;
        _desc.text = prev.description;
        _phone.text = prev.phone;
        _source = prev.source;
        _type = prev.sellerType;
        _photos.addAll(prev.photoPaths);
        if (prev.storeName == user.name) _store.clear();
      }
    }
  }

  @override
  void dispose() {
    _store.dispose();
    _city.dispose();
    _address.dispose();
    _phone.dispose();
    _desc.dispose();
    super.dispose();
  }

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= _maxPhotos) return;
    try {
      final x = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (x != null && mounted) {
        _newFiles[x.path] = x;
        setState(() => _photos.add(x.path));
      }
    } catch (_) {
      _say('Foto tidak bisa dibuka. Coba lagi.');
    }
  }

  Future<void> _submit(UserAccount user) async {
    setState(() => _submitted = true);

    final formOk = _formKey.currentState!.validate();
    final agreeOk = _a1 && _a2 && _a3;
    if (!formOk || !agreeOk) return;

    setState(() => _loading = true);

    // Foto baru diunggah dulu; foto lama (sudah di server) dipakai apa adanya.
    final photoUrls = <String>[];
    for (final p in _photos) {
      final file = _newFiles[p];
      if (file == null) {
        photoUrls.add(p);
        continue;
      }
      try {
        final path = await ApiClient.instance.uploadImage(
          await file.readAsBytes(),
          file.name.isEmpty ? 'foto.jpg' : file.name,
        );
        photoUrls.add(ApiConfig.imageUrl(path)!);
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _loading = false);
        _say(e.message);
        return;
      }
    }

    final err = await AuthController.instance.submitSellerApplication(
      SellerApplication(
        email: user.email,
        storeName: _store.text.trim().isEmpty
            ? user.name
            : _store.text.trim(),
        sellerType: _type,
        photoPaths: photoUrls,
        productTypes: const ['Kompos'],
        source: _source,
        city: _city.text.trim(),
        address: _address.text.trim(),
        phone: _phone.text.trim(),
        description: _desc.text.trim(),
        submittedAt: DateTime.now(),
        status: ApplicationStatus.menunggu,
      ),
    );

    if (!mounted) return;
    setState(() => _loading = false);
    if (err != null) {
      _say(err);
      return;
    }
    _reapply = false;
    _say('Pengajuan terkirim. Menunggu verifikasi admin.');
  }

  // ======================= Tampilan =======================

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthController.instance,
      builder: (context, _) {
        final user = AuthController.instance.current;

        if (user == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Jadi Penjual / Mitra')),
            body: const EmptyState(
              icon: Icons.lock_outline_rounded,
              title: 'Masuk dulu',
              message: 'Kamu perlu masuk sebagai pembeli untuk mengajukan.',
            ),
          );
        }

        if (user.role == UserRole.penjual) return _approvedView();

        final app = AuthController.instance.applicationOf(user.email);
        if (app != null && app.status == ApplicationStatus.menunggu) {
          return _pendingView(user, app);
        }
        if (app != null &&
            app.status == ApplicationStatus.ditolak &&
            !_reapply) {
          return _rejectedView(app);
        }
        return _formView(user);
      },
    );
  }

  Widget _banner({
    required IconData icon,
    required Color fg,
    required Color bg,
    required String title,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(text, style: const TextStyle(fontSize: 13, height: 1.4)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(SellerApplication a) {
    return AppCard(
      child: Column(
        children: [
          _infoRow('Jenis penjual', a.sellerType.label),
          _infoRow('Nama toko', a.storeName),
          _infoRow('Jenis produk', a.productTypes.join(', ')),
          _infoRow('Sumber produk', a.source),
          _infoRow('Lokasi', a.city),
          _infoRow('Nomor HP', a.phone),
          _infoRow('Diajukan', formatTanggal(a.submittedAt)),
        ],
      ),
    );
  }

  // ---- Disetujui ----
  Widget _approvedView() {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadi Penjual / Mitra')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _banner(
            icon: Icons.check_circle_rounded,
            fg: AppColors.primary,
            bg: AppColors.primarySoft,
            title: 'Kamu sudah menjadi Penjual / Mitra',
            text:
                'Pengajuanmu disetujui. Kamu bisa menambah produk, mengelola stok, dan memproses pesanan.',
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Buka dashboard penjual',
            icon: Icons.dashboard_outlined,
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => const SellerDashboardScreen(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Menunggu verifikasi ----
  Widget _pendingView(UserAccount user, SellerApplication app) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadi Penjual / Mitra')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _banner(
            icon: Icons.hourglass_top_rounded,
            fg: AppColors.warning,
            bg: AppColors.warningSoft,
            title: 'Menunggu verifikasi',
            text:
                'Pengajuanmu sudah diterima. Hasilnya akan muncul di sini setelah diperiksa admin.',
          ),
          const SizedBox(height: 16),
          _summaryCard(app),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Periksa status',
            outlined: true,
            onPressed: () async {
              await AuthController.instance.refreshApplicationStatus();
              if (mounted) _say('Status diperbarui');
            },
          ),
          const SizedBox(height: 8),
          const Text(
            'Keputusan dibuat admin. Setelah disetujui, tekan "Periksa status" lalu buka Dashboard Penjual.',
            style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  // ---- Ditolak ----
  Widget _rejectedView(SellerApplication app) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadi Penjual / Mitra')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _banner(
            icon: Icons.cancel_outlined,
            fg: AppColors.danger,
            bg: AppColors.dangerSoft,
            title: 'Pengajuan ditolak',
            text: app.rejectionNote ?? 'Lengkapi data lalu ajukan kembali.',
          ),
          const SizedBox(height: 16),
          _summaryCard(app),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Ajukan ulang',
            icon: Icons.refresh_rounded,
            onPressed: () => setState(() {
              _reapply = true;
              _submitted = false;
              _a1 = _a2 = _a3 = false;
            }),
          ),
        ],
      ),
    );
  }

  // ---- Formulir ----
  Widget _requirementRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline_rounded,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13, height: 1.35)),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(
          text,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      );

  Widget _errorText(String text) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.danger,
            fontWeight: FontWeight.w600,
          ),
        ),
      );

  Widget _agree(String text, bool value, ValueChanged<bool> onChanged) {
    return CheckboxListTile(
      value: value,
      onChanged: (v) => onChanged(v ?? false),
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: AppColors.primary,
      title: Text(text, style: const TextStyle(fontSize: 13, height: 1.35)),
    );
  }

  Widget _formView(UserAccount user) {
    final auto = _submitted
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;

    return Scaffold(
      appBar: AppBar(title: const Text('Jadi Penjual / Mitra')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mulai berjualan dengan mudah',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Kamu tidak perlu punya toko atau izin usaha untuk mulai berjualan.',
                    style: TextStyle(fontSize: 13, height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  _requirementRow('Punya akun EcoHome dan nomor HP aktif'),
                  _requirementRow(
                    'Menjual hasil olahan sampah organik: kompos',
                  ),
                  _requirementRow(
                    'Alamat lengkapmu tidak ditampilkan ke pembeli, hanya kota',
                  ),
                ],
              ),
            ),

            _sectionLabel('Kamu berjualan sebagai'),
            RadioGroup<SellerType>(
              groupValue: _type,
              onChanged: (v) => setState(() => _type = v ?? _type),
              child: Column(
                children: [
                  for (final t in SellerType.values)
                    RadioListTile<SellerType>(
                      value: t,
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: AppColors.primary,
                      title: Text(
                        t.label,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                      subtitle:
                          Text(t.hint, style: const TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ),

            _sectionLabel('Nama toko (boleh dikosongkan)'),
            TextFormField(
              controller: _store,
              autovalidateMode: auto,
              textCapitalization: TextCapitalization.words,
              decoration: appInputDecoration(
                'Nama toko',
                hint: 'Kosong = memakai namamu: ${user.name}',
                prefixIcon: const Icon(Icons.storefront_outlined),
              ),
              validator: (v) {
                final t = v?.trim() ?? '';
                return (t.isNotEmpty && t.length < 3)
                    ? 'Minimal 3 huruf, atau kosongkan'
                    : null;
              },
            ),

            _sectionLabel('Sumber produk'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _sources)
                  ChoiceChip(
                    label: Text(s),
                    selected: _source == s,
                    onSelected: (_) => setState(() => _source = s),
                    showCheckmark: false,
                    selectedColor: AppColors.primarySoft,
                    backgroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    side: BorderSide(
                      color: _source == s
                          ? AppColors.primary
                          : AppColors.border,
                    ),
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _source == s
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
              ],
            ),

            _sectionLabel('Lokasi dan kontak'),
            TextFormField(
              controller: _city,
              autovalidateMode: auto,
              textCapitalization: TextCapitalization.words,
              decoration: appInputDecoration(
                'Kota / kabupaten',
                hint: 'Contoh: Kab. Tegal',
                prefixIcon: const Icon(Icons.location_city_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Isi kota atau kabupaten usaha'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              autovalidateMode: auto,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: appInputDecoration(
                'Alamat lengkap (tidak ditampilkan ke pembeli)',
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Isi alamat agar kurir bisa menjemput (minimal 10 karakter)'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phone,
              autovalidateMode: auto,
              keyboardType: TextInputType.phone,
              decoration: appInputDecoration(
                'Nomor HP aktif',
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Isi nomor HP aktif';
                return validateOptionalPhone(v);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _desc,
              autovalidateMode: auto,
              minLines: 3,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: appInputDecoration(
                'Ceritakan produkmu',
                hint: 'Contoh: kompos dari sisa dapur, dibuat sendiri di rumah',
              ),
              validator: (v) => (v == null || v.trim().length < 20)
                  ? 'Deskripsi minimal 20 karakter'
                  : null,
            ),

            _sectionLabel('Foto produk atau tempat produksi (boleh dilewati)'),
            SizedBox(
              height: 96,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (var i = 0; i < _photos.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: AppImage(
                              assetPath: _photos[i],
                              width: 96,
                              height: 96,
                              radius: 12,
                            ),
                          ),
                          Positioned(
                            right: 2,
                            top: 2,
                            child: InkWell(
                              onTap: () => setState(() => _photos.removeAt(i)),
                              child: const CircleAvatar(
                                radius: 11,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.close,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (_photos.length < _maxPhotos)
                    InkWell(
                      onTap: _addPhoto,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                          color: Colors.white,
                        ),
                        child: const Icon(Icons.add_a_photo_outlined,
                            color: AppColors.primary),
                      ),
                    ),
                ],
              ),
            ),

            _sectionLabel('Pernyataan'),
            _agree(
              'Data yang saya isi benar dan dapat dipertanggungjawabkan.',
              _a1,
              (v) => setState(() => _a1 = v),
            ),
            _agree(
              'Produk yang saya jual sesuai deskripsi dan tidak mengandung bahan berbahaya.',
              _a2,
              (v) => setState(() => _a2 = v),
            ),
            _agree(
              'Saya menyetujui ketentuan mitra EcoHome, termasuk pemeriksaan data oleh admin.',
              _a3,
              (v) => setState(() => _a3 = v),
            ),
            if (_submitted && !(_a1 && _a2 && _a3))
              _errorText('Semua pernyataan harus disetujui'),

            const SizedBox(height: 14),
            const Text(
              'Tidak perlu mengunggah KTP atau izin usaha. Admin hanya memeriksa data dan foto yang kamu isi. Usaha terdaftar bisa menambahkan izin nanti.',
              style: TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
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
              label: 'Kirim Pengajuan',
              icon: Icons.send_rounded,
              loading: _loading,
              onPressed: () => _submit(user),
            ),
          ),
        ),
      ),
    );
  }
}