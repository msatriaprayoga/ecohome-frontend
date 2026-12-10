import '../core/api/api_config.dart';

enum ApplicationStatus { menunggu, disetujui, ditolak }

extension ApplicationStatusX on ApplicationStatus {
  String get label => switch (this) {
        ApplicationStatus.menunggu => 'Menunggu verifikasi',
        ApplicationStatus.disetujui => 'Disetujui',
        ApplicationStatus.ditolak => 'Ditolak',
      };
}

/// Jenis penjual. Tidak ada yang wajib punya izin usaha.
enum SellerType { rumahan, kelompok, usaha }

extension SellerTypeX on SellerType {
  String get label => switch (this) {
        SellerType.rumahan => 'Perorangan / rumahan',
        SellerType.kelompok => 'Kelompok / bank sampah',
        SellerType.usaha => 'Usaha terdaftar',
      };

  String get hint => switch (this) {
        SellerType.rumahan =>
          'Olah sendiri di rumah. Tidak perlu toko atau izin usaha.',
        SellerType.kelompok =>
          'Dikelola bersama, misalnya PKK, bank sampah, atau komunitas.',
        SellerType.usaha => 'Sudah punya usaha atau izin (NIB/PIRT).',
      };
}

class SellerApplication {
  const SellerApplication({
    required this.email,
    required this.storeName,
    required this.productTypes,
    required this.source,
    required this.city,
    required this.address,
    required this.phone,
    required this.description,
    required this.submittedAt,
    required this.status,
    this.rejectionNote,
    this.sellerType = SellerType.rumahan,
    this.photoPaths = const [],
  });

  final String email;
  final String storeName;
  final List<String> productTypes;
  final String source;
  final String city;
  final String address;
  final String phone;
  final String description;
  final DateTime submittedAt;
  final ApplicationStatus status;
  final String? rejectionNote;
  final SellerType sellerType;

  /// Foto produk / tempat produksi (opsional).
  final List<String> photoPaths;

  factory SellerApplication.fromJson(Map<String, dynamic> j) => SellerApplication(
        email: (j['email'] as String?) ?? '',
        storeName: j['storeName'] as String,
        productTypes: [for (final t in (j['productTypes'] as List)) t as String],
        source: j['source'] as String,
        city: j['city'] as String,
        address: j['address'] as String,
        phone: j['phone'] as String,
        description: j['description'] as String,
        submittedAt: DateTime.parse(j['submittedAt'] as String).toLocal(),
        status: ApplicationStatus.values.byName(j['status'] as String),
        rejectionNote: j['rejectionNote'] as String?,
        sellerType: SellerType.values.byName((j['sellerType'] as String?) ?? 'rumahan'),
        photoPaths: [
          for (final u in (j['photoUrls'] as List? ?? const []))
            ApiConfig.imageUrl(u as String)!,
        ],
      );

  SellerApplication copyWith({
    ApplicationStatus? status,
    String? rejectionNote,
  }) {
    return SellerApplication(
      email: email,
      storeName: storeName,
      productTypes: productTypes,
      source: source,
      city: city,
      address: address,
      phone: phone,
      description: description,
      submittedAt: submittedAt,
      status: status ?? this.status,
      rejectionNote: rejectionNote ?? this.rejectionNote,
      sellerType: sellerType,
      photoPaths: photoPaths,
    );
  }
}