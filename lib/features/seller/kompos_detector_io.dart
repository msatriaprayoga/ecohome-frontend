import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

import 'kompos_check.dart';

/// Mendeteksi apakah foto produk adalah kompos, memakai model buatan sendiri
/// (MobileNetV2, dilatih di Colab) yang berjalan langsung di HP tanpa internet.
///
/// Spesifikasi model (dibaca dari model_gambarkompos.keras):
/// - input  : 1 x 224 x 224 x 3, float32, nilai piksel 0..255 (APA ADANYA)
///            Normalisasi (x/127.5 - 1) sudah ada di dalam model. Jangan dibagi 255 lagi.
/// - output : 1 angka sigmoid = peluang kelas "1_DITERIMA" (kompos)
class KomposDetector {
  KomposDetector._();
  static final KomposDetector instance = KomposDetector._();

  static const _asset = 'assets/model/kompos_detector.tflite';
  static const _size = 224;

  Interpreter? _interpreter;

  /// Mengembalikan null kalau pemeriksaan tidak bisa dilakukan (model gagal
  /// dimuat, foto rusak). Pemanggil sebaiknya menganggap null sebagai "lolos".
  Future<KomposCheck?> check(String imagePath) async {
    try {
      _interpreter ??= await Interpreter.fromAsset(_asset);

      final decoded = img.decodeImage(await File(imagePath).readAsBytes());
      if (decoded == null) return null;
      final oriented = img.bakeOrientation(decoded); // foto kamera HP sering miring
      final resized = img.copyResize(oriented, width: _size, height: _size);

      final input = Float32List(_size * _size * 3);
      var i = 0;
      for (final p in resized) {
        input[i++] = p.r.toDouble();
        input[i++] = p.g.toDouble();
        input[i++] = p.b.toDouble();
      }

      final output = [
        [0.0]
      ];
      _interpreter!.run(input.reshape([1, _size, _size, 3]), output);
      return KomposCheck(output[0][0]);
    } catch (e) {
      debugPrint('KomposDetector gagal: $e');
      return null;
    }
  }
}
