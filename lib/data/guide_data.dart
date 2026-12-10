import 'package:flutter/material.dart';
import '../models/guide.dart';

/// Konten panduan bersifat umum. Parameter teknis (suhu, kelembapan,
/// takaran, durasi) berbeda tiap metode, jadi tidak ditetapkan di sini.
class GuideData {
  GuideData._();

  static const Guide compost = Guide(
    id: 'compost',
    title: 'Produksi Kompos',
    subtitle: 'Ubah sisa sayur dan daun jadi kompos',
    description:
        'Belajar membuat kompos dari sisa dapur dan daun kering, dari memilih bahan sampai mengemas hasil untuk dijual.',
    difficulty: 'Mudah',
    duration: 'Beberapa minggu - bulan (tergantung metode)',
    icon: Icons.grass_rounded,
    tools: [
      'Wadah atau komposter sesuai metode',
      'Bahan organik basah (sisa sayur, kulit buah)',
      'Bahan organik kering (daun kering, dan sejenisnya)',
      'Alat pengaduk dan sarung tangan',
      'Penutup wadah',
      'Timbangan dan buku catatan',
    ],
    steps: [
      GuideStep(
        title: 'Mengenal dan memilih bahan organik',
        description:
            'Kenali bahan yang cocok dan tidak cocok untuk dikomposkan sebelum mulai.',
        icon: Icons.search_rounded,
        checklist: [
          'Kenali bahan basah, misalnya sisa sayur dan kulit buah',
          'Kenali bahan kering, misalnya daun kering',
          'Catat bahan organik yang tersedia di rumahmu',
          'Pisahkan bahan yang tidak boleh masuk: plastik, logam, kaca, puntung rokok',
        ],
        tips: [
          'Mulai dari bahan yang paling mudah kamu dapatkan setiap hari.',
          'Pilih satu metode dulu, lalu ikuti aturan metode itu dengan konsisten.',
        ],
        warning:
            'Bahan yang tidak sesuai metode bisa menimbulkan bau atau mengundang hama. Cek aturan bahan pada metode yang kamu pilih.',
      ),
      GuideStep(
        title: 'Menyiapkan alat dan wadah',
        description:
            'Siapkan wadah dan perlengkapan sesuai skala dan metode yang dipilih.',
        icon: Icons.inventory_2_rounded,
        checklist: [
          'Pilih metode (misalnya komposter ember atau tumpukan) sesuai ruang',
          'Siapkan wadah dengan aliran udara dan pembuangan air sesuai metode',
          'Siapkan alat pengaduk, sarung tangan, dan penutup',
          'Tentukan lokasi yang terlindung dari hujan dan mudah dijangkau',
        ],
        tips: [
          'Skala kecil dulu lebih mudah dipantau untuk pemula.',
          'Letakkan di tempat yang tidak mengganggu tetangga.',
        ],
      ),
      GuideStep(
        title: 'Memilah dan menyiapkan bahan',
        description:
            'Bahan yang sudah dipilah dan diperkecil ukurannya lebih mudah terurai.',
        icon: Icons.content_cut_rounded,
        checklist: [
          'Pisahkan bahan organik dari sampah anorganik',
          'Cacah bahan menjadi potongan kecil',
          'Tiriskan bahan yang terlalu basah',
          'Kelompokkan bahan basah dan kering di wadah terpisah',
        ],
        tips: [
          'Timbang bahan masuk agar bisa dicatat di Catatan Produksi.',
        ],
      ),
      GuideStep(
        title: 'Mencampurkan bahan sesuai metode',
        description:
            'Campur atau susun bahan mengikuti metode yang kamu pilih.',
        icon: Icons.layers_rounded,
        checklist: [
          'Susun atau campur bahan sesuai petunjuk metode',
          'Sesuaikan perbandingan bahan basah dan kering menurut metode',
          'Tambahkan starter atau dekomposer jika metodenya memakai',
          'Tutup wadah atau tumpukan',
        ],
        tips: [
          'Tulis tanggal mulai pada wadah.',
          'Foto kondisi awal untuk dokumentasi.',
        ],
        warning:
            'Perbandingan bahan berbeda tiap metode. Ikuti sumber yang valid, bukan perkiraan.',
      ),
      GuideStep(
        title: 'Memantau kelembapan, suhu, aroma, dan penguraian',
        description:
            'Pantau kondisi secara berkala dan catat perubahannya.',
        icon: Icons.monitor_heart_rounded,
        checklist: [
          'Periksa kelembapan: media lembap tetapi tidak becek',
          'Perhatikan aroma dan catat perubahannya',
          'Amati suhu dan tanda penguraian bahan',
          'Catat hasil pengamatan di Catatan Produksi',
        ],
        tips: [
          'Pantau pada jam yang sama supaya perbandingannya adil.',
          'Foto berkala memudahkan kamu melihat perkembangan.',
        ],
        warning:
            'Bau menyengat atau media terlalu becek menandakan kondisi perlu disesuaikan. Tanyakan ke EcoBot atau ikuti panduan metodemu.',
      ),
      GuideStep(
        title: 'Melakukan perawatan sesuai metode',
        description:
            'Lakukan perawatan rutin agar proses berjalan baik.',
        icon: Icons.autorenew_rounded,
        checklist: [
          'Aduk atau balik sesuai jadwal metode',
          'Tambahkan bahan kering jika terlalu basah, atau sedikit air jika terlalu kering',
          'Jaga dari hama dan hewan pengganggu',
          'Lindungi dari hujan langsung',
        ],
        tips: [
          'Buat jadwal pengingat agar perawatan tidak terlewat.',
        ],
      ),
      GuideStep(
        title: 'Memeriksa kematangan kompos',
        description:
            'Pastikan kompos benar-benar matang sebelum dipakai atau dijual.',
        icon: Icons.fact_check_rounded,
        checklist: [
          'Periksa warna, tekstur, dan aroma',
          'Pastikan bahan asal sudah tidak dikenali',
          'Bandingkan dengan kriteria kematangan pada metode yang kamu pakai',
          'Jika ragu, diamkan lebih lama dan periksa lagi',
        ],
        tips: [
          'Minta pendapat pengelola bank sampah atau pembimbing jika belum yakin.',
        ],
        warning:
            'Kompos yang belum matang bisa merugikan tanaman jika dipakai terlalu cepat.',
      ),
      GuideStep(
        title: 'Mengemas dan mencatat hasil produksi',
        description:
            'Rapikan hasil dan catat data produksi untuk perbaikan berikutnya.',
        icon: Icons.inventory_rounded,
        checklist: [
          'Pisahkan bagian yang masih kasar',
          'Timbang hasil akhir',
          'Kemas dengan label tanggal dan jenis',
          'Catat berat hasil, biaya, dan catatan untuk produksi berikutnya',
        ],
        tips: [
          'Hasil yang sudah dikemas bisa dijual lewat Marketplace EcoHome.',
        ],
      ),
    ],
  );

  static const List<Guide> all = [compost];
}