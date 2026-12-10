import 'package:flutter/material.dart';
import 'app.dart';
import 'data/product_repository.dart';
import 'features/account/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Pulihkan sesi login (jika ada) dan muat produk dari backend.
  // Keduanya tidak melempar error bila server belum menyala.
  await AuthController.instance.restore();
  await ProductRepository.instance.load();
  runApp(const EcoHomeApp());
}
