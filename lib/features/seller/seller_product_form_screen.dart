import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_config.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_image.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/dummy_data.dart';
import '../../data/product_repository.dart';
import '../../models/product.dart';
import '../account/auth_controller.dart';
import 'kompos_detector.dart';

class SellerProductFormScreen extends StatefulWidget {
  const SellerProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<SellerProductFormScreen> createState() => _SellerProductFormScreenState();
}

class _SellerProductFormScreenState extends State<SellerProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _unit;
  late final TextEditingController _stock;
  late final TextEditingController _location;
  late final TextEditingController _description;
  late String _category;
  final _picker = ImagePicker();
  XFile? _picked; // foto baru yang belum diunggah
  bool _saving = false;

  /// Path foto produk (file lokal, atau blob URL di web). Null = belum ada foto.
  String? _imagePath;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?.name ?? '');
    _price = TextEditingController(text: product?.price.toString() ?? '');
    _unit = TextEditingController(text: product?.unit ?? '');
    _stock = TextEditingController(text: product?.stock.toString() ?? '');
    _location = TextEditingController(text: product?.location ?? '');
    _description = TextEditingController(text: product?.description ?? '');
    _category = product?.category ?? DummyData.categories.first.name;
    _imagePath = product?.imagePath;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _unit.dispose();
    _stock.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _required(String? value) => value == null || value.trim().isEmpty ? 'Wajib diisi' : null;

  String? _positiveInt(String? value) {
    final number = int.tryParse(value ?? '');
    return number == null || number < 0 ? 'Masukkan angka yang valid' : null;
  }

  /// Kamera hanya ditawarkan di HP; di web/desktop cukup galeri/berkas.
  bool get _cameraAvailable =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 80,
      );
      if (picked == null || !mounted) return; // dibatalkan
      final previous = _imagePath;
      final previousPicked = _picked;
      setState(() {
        _picked = picked;
        _imagePath = picked.path;
      });

      final result = await KomposDetector.instance.check(picked.path);
      if (!mounted || result == null || result.isKompos) return;
      final keep = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Foto ini sepertinya bukan kompos'),
          content: const Text(
              'Pakai foto kompos yang jelas dan terang agar pembeli percaya. '
              'Kalau fotonya sudah benar, kamu tetap boleh memakainya.'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Ganti foto')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Tetap pakai')),
          ],
        ),
      );
      if (keep == false && mounted) {
        setState(() {
          _imagePath = previous;
          _picked = previousPicked;
        });
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto tidak bisa dibuka. Periksa izin kamera/galeri lalu coba lagi.')),
      );
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_cameraAvailable)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Ambil foto'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(_cameraAvailable ? 'Pilih dari galeri' : 'Pilih foto'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_imagePath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                title: const Text('Hapus foto'),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  setState(() {
                    _imagePath = null;
                    _picked = null;
                  });
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker() {
    final category = DummyData.categories.firstWhere(
      (item) => item.name == _category,
      orElse: () => DummyData.categories.first,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Foto produk', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _showImageSourceSheet,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AppImage(assetPath: _imagePath, icon: category.icon, radius: 16),
                Positioned(
                  right: 10,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_a_photo_outlined, size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Text(
                          _imagePath == null ? 'Tambah foto' : 'Ganti foto',
                          style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Opsional. Foto yang jelas dan terang membuat produkmu lebih menarik.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }

  void _say(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final old = widget.product;
    setState(() => _saving = true);

    // Foto: unggah dulu kalau memilih yang baru; kalau tidak, pertahankan yang lama.
    String? imageUrl = ApiConfig.toRelative(_imagePath);
    final picked = _picked;
    if (picked != null) {
      try {
        imageUrl = await ApiClient.instance.uploadImage(
          await picked.readAsBytes(),
          picked.name.isEmpty ? 'foto.jpg' : picked.name,
        );
      } on ApiException catch (e) {
        if (!mounted) return;
        setState(() => _saving = false);
        _say(e.message);
        return;
      }
    }

    final err = await ProductRepository.instance.saveSeller(
      id: old?.id,
      name: _name.text.trim(),
      category: _category,
      price: int.parse(_price.text),
      unit: _unit.text.trim(),
      stock: int.parse(_stock.text),
      location: _location.text.trim(),
      description: _description.text.trim(),
      imageUrl: imageUrl,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (err != null) {
      _say(err);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.product != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Ubah Produk' : 'Tambah Produk')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _photoPicker(),
            const SizedBox(height: 18),
            TextFormField(controller: _name, decoration: const InputDecoration(labelText: 'Nama produk'), validator: _required),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: [for (final item in DummyData.categories) DropdownMenuItem(value: item.name, child: Text(item.name))],
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _price, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga (Rp)'), validator: _positiveInt),
            const SizedBox(height: 12),
            TextFormField(controller: _unit, decoration: const InputDecoration(labelText: 'Satuan'), validator: _required),
            const SizedBox(height: 12),
            TextFormField(controller: _stock, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stok'), validator: _positiveInt),
            const SizedBox(height: 12),
            TextFormField(controller: _location, decoration: const InputDecoration(labelText: 'Lokasi'), validator: _required),
            const SizedBox(height: 12),
            TextFormField(controller: _description, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'Deskripsi'), validator: _required),
            const SizedBox(height: 22),
            PrimaryButton(label: editing ? 'Simpan Perubahan' : 'Tambah Produk', icon: Icons.save_outlined, onPressed: _save),
            const SizedBox(height: 10),
            const Text('Produk yang aktif dan memiliki stok akan ditampilkan di marketplace.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}