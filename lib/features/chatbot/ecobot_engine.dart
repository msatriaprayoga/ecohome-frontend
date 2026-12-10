import 'package:flutter/material.dart';
import '../../data/dummy_data.dart';
import '../../data/guide_data.dart';
import '../../models/product.dart';
import 'chat_models.dart';

class EcoBotReply {
  EcoBotReply(this.text, [this.actions = const []]);

  final String text;
  final List<BotAction> actions;
}

/// Jawaban berbasis aturan kata kunci (DUMMY, bukan AI sungguhan).
class EcoBotEngine {
  EcoBotEngine._();

  static const String greeting =
      'Halo! Aku EcoBot, asisten demo EcoHome. Aku bisa membantu soal membuat kompos: bahan apa yang boleh dipakai, cara mencampur, mengatasi bau atau lalat, mengenali kompos yang sudah matang, sampai cara menjualnya. Mau mulai dari mana?';

  static const List<String> quickQuestions = [
    'Bagaimana cara membuat kompos?',
    'Bahan apa saja yang boleh dikomposkan?',
    'Bagaimana cara mengurangi bau pada kompos?',
    'Bagaimana tahu kompos sudah matang?',
    'Bagaimana cara menjual hasil kompos?',
  ];

  static List<BotAction> get startActions => [
        BotAction.guide(GuideData.compost),
      ];

  static Product _product(String id) =>
      DummyData.products.firstWhere((p) => p.id == id);

  static EcoBotReply reply(String input) {
    final cleaned =
        input.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    final tokens =
        cleaned.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    bool has(List<String> keys) => keys.any((k) => cleaned.contains(k));

    // ---- Terima kasih ----
    if (has(['terima kasih', 'terimakasih', 'makasih', 'thanks'])) {
      return EcoBotReply(
        'Sama-sama! Kabari aku kalau ada kendala saat membuat kompos atau pertanyaan lain.',
      );
    }

    // ---- Sapaan ----
    const greets = ['halo', 'hai', 'hi', 'hello', 'pagi', 'siang', 'sore', 'malam'];
    if (tokens.length <= 3 && tokens.any(greets.contains)) {
      return EcoBotReply(
        'Halo! Ada yang bisa aku bantu soal membuat kompos atau menjual hasilnya?',
        startActions,
      );
    }

    // ---- Maggot (di luar fokus aplikasi) ----
    if (has(['maggot', 'bsf'])) {
      return EcoBotReply(
        'EcoHome sekarang fokus pada kompos, jadi panduan budidaya maggot BSF tidak tersedia lagi. Kalau kamu ingin mengolah sampah dapur, kompos adalah titik awal yang paling mudah. Mau aku tunjukkan langkahnya?',
        [
          BotAction.guide(GuideData.compost),
        ],
      );
    }

    // ---- Lalat, belatung, hama ----
    if (has(['lalat', 'belatung', 'larva', 'ulat', 'hama', 'semut', 'tikus'])) {
      return EcoBotReply(
        'Lalat, belatung, atau hewan pengganggu biasanya datang karena ada bahan yang mudah membusuk dan terbuka di permukaan. Yang umumnya membantu: tutup sisa makanan dengan lapisan bahan kering seperti daun kering atau serbuk gergaji, jangan memasukkan daging, ikan, atau sisa makanan berminyak, jaga agar tumpukan tidak terlalu basah, dan pakai wadah berpenutup yang berventilasi.',
        [
          BotAction.guideStep(
            GuideData.compost,
            2,
            label: 'Panduan: memilah bahan',
          ),
          BotAction.guideStep(
            GuideData.compost,
            4,
            label: 'Panduan: memantau kompos',
          ),
        ],
      );
    }

    // ---- Bau ----
    if (has(['bau', 'busuk', 'menyengat', 'amis'])) {
      return EcoBotReply(
        'Bau yang menyengat umumnya tanda kondisi perlu disesuaikan. Hal yang bisa dicek: apakah tumpukan terlalu basah atau becek, apakah sirkulasi udara cukup, apakah bahan basah (sisa sayur dan buah) terlalu banyak dibanding bahan kering (daun kering, kardus sobekan), dan apakah ada bahan yang tidak cocok seperti daging atau minyak. Bau amonia biasanya berarti kurang bahan kering, bau busuk biasanya berarti terlalu basah dan kurang udara. Tambahkan bahan kering dan aduk atau balik tumpukan. Kalau bau tetap kuat, tanyakan ke pengelola bank sampah atau pembimbing.',
        [
          BotAction.guideStep(
            GuideData.compost,
            4,
            label: 'Panduan: memantau kompos',
          ),
          BotAction.guideStep(
            GuideData.compost,
            5,
            label: 'Panduan: perawatan rutin',
          ),
        ],
      );
    }

    // ---- Kematangan ----
    if (has(['matang', 'siap pakai', 'kapan panen', 'berapa lama', 'lama'])) {
      return EcoBotReply(
        'Kompos yang matang umumnya berwarna gelap kecokelatan, bertekstur remah dan gembur, berbau seperti tanah, bahan aslinya tidak lagi tampak jelas, dan suhu tumpukan sudah turun mendekati suhu udara. Lama prosesnya berbeda tiap metode, sering kali beberapa minggu sampai beberapa bulan. Kalau masih berbau menyengat atau terasa panas, biarkan dulu dan lanjutkan perawatan.',
        [
          BotAction.guideStep(
            GuideData.compost,
            6,
            label: 'Panduan: memeriksa kematangan',
          ),
        ],
      );
    }

    // ---- Bahan ----
    if (has(['bahan', 'sisa', 'boleh', 'tidak boleh', 'dikomposkan', 'sampah'])) {
      return EcoBotReply(
        'Umumnya cocok: sisa sayur dan buah, kulit buah, ampas kopi dan teh, kulit telur, daun kering, dan serasah. Umumnya dihindari untuk kompos rumahan: daging, ikan, tulang, produk susu, minyak, sisa makanan berlemak, kotoran hewan peliharaan, dan plastik atau bahan non-organik. Campurkan bahan basah (hijau) dengan bahan kering (cokelat) agar tidak becek dan tidak berbau.',
        [
          BotAction.guideStep(
            GuideData.compost,
            0,
            label: 'Panduan: memilih bahan organik',
          ),
          BotAction.guideStep(
            GuideData.compost,
            2,
            label: 'Panduan: memilah bahan',
          ),
        ],
      );
    }

    // ---- Kering / kelembapan ----
    if (has(['kering', 'basah', 'lembap', 'lembab', 'becek', 'kelembapan'])) {
      return EcoBotReply(
        'Kelembapan ideal kira-kira seperti spons yang diperas: lembap tapi tidak menetes. Kalau terlalu basah, tambahkan bahan kering dan aduk. Kalau terlalu kering dan proses terasa lambat, percikkan sedikit air sambil diaduk.',
        [
          BotAction.guideStep(
            GuideData.compost,
            4,
            label: 'Panduan: memantau kelembapan',
          ),
        ],
      );
    }

    // ---- Menjual ----
    if (has(['jual', 'menjual', 'dijual', 'penjualan', 'harga'])) {
      return EcoBotReply(
        'Alur umumnya: pastikan kompos sudah matang, timbang dan kemas dengan label tanggal dan jenis, lalu catat berat hasil dan biaya di Catatan Produksi supaya kamu tahu biaya per kg. Setelah itu daftar jadi mitra dan pasang produkmu di marketplace. Kamu tidak perlu punya toko atau izin usaha untuk mulai.',
        [
          BotAction.guideStep(
            GuideData.compost,
            7,
            label: 'Panduan: mengemas hasil',
          ),
          BotAction.tab(2, 'Catatan produksi', Icons.edit_note_rounded),
          BotAction.tab(1, 'Buka Marketplace', Icons.storefront_rounded),
        ],
      );
    }

    // ---- Belanja ----
    if (has(['beli', 'belanja', 'toko', 'produk', 'marketplace'])) {
      return EcoBotReply(
        'Di Marketplace ada kompos dan perlengkapan pengomposan. Ini beberapa contoh produk (data demo):',
        [
          BotAction.product(_product('p1')),
          BotAction.product(_product('p2')),
          BotAction.product(_product('p7')),
          BotAction.tab(1, 'Lihat semua produk', Icons.storefront_rounded),
        ],
      );
    }

    // ---- Kompos / cara membuat ----
    if (has(['kompos', 'pupuk', 'dekomposer', 'cara', 'membuat', 'mulai'])) {
      return EcoBotReply(
        'Garis besarnya, membuat kompos terdiri dari beberapa tahap: kenali dan pilah bahan organik, siapkan wadah, campur bahan basah dan kering sesuai metode, pantau kelembapan dan aroma, rawat secara rutin dengan mengaduk atau membalik tumpukan, lalu periksa kematangan sebelum dikemas. Perbandingan bahan dan lama prosesnya berbeda tiap metode, jadi ikuti sumber yang valid. Panduan 8 tahap dengan checklist ada di bawah.',
        [
          BotAction.guide(GuideData.compost),
          BotAction.guideStep(
            GuideData.compost,
            0,
            label: 'Mulai: memilih bahan organik',
          ),
        ],
      );
    }

    // ---- Tidak dikenali ----
    return EcoBotReply(
      'Maaf, aku belum paham pertanyaan itu. Aku masih versi demo berbasis aturan, jadi hanya mengenali topik tertentu. Coba tanyakan tentang cara membuat kompos, bahan yang boleh dipakai, bau atau lalat, tanda kompos matang, atau cara menjual hasilnya.',
    );
  }
}