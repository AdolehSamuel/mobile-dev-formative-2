import 'package:catalyst/models/enums.dart';

class Startup {
  const Startup({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.tagline,
    required this.description,
    required this.sector,
    required this.verificationStatus,
    required this.aluRegistrationCode,
    required this.website,
    required this.foundedYear,
    required this.teamSize,
    this.logoUrl,
    this.createdAt,
  });

  final String id;
  final String ownerId;
  final String name;
  final String tagline;
  final String description;
  final String sector;
  final VerificationStatus verificationStatus;
  final String aluRegistrationCode;
  final String website;
  final int foundedYear;
  final int teamSize;
  final String? logoUrl;
  final DateTime? createdAt;

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  String get initials {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '?';
    }
    return trimmed.substring(0, 1).toUpperCase();
  }

  Startup copyWith({
    String? name,
    String? tagline,
    String? description,
    String? sector,
    VerificationStatus? verificationStatus,
    String? aluRegistrationCode,
    String? website,
    int? foundedYear,
    int? teamSize,
    String? logoUrl,
  }) {
    return Startup(
      id: id,
      ownerId: ownerId,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      sector: sector ?? this.sector,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      aluRegistrationCode: aluRegistrationCode ?? this.aluRegistrationCode,
      website: website ?? this.website,
      foundedYear: foundedYear ?? this.foundedYear,
      teamSize: teamSize ?? this.teamSize,
      logoUrl: logoUrl ?? this.logoUrl,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'tagline': tagline,
      'description': description,
      'sector': sector,
      'verificationStatus': verificationStatus.name,
      'aluRegistrationCode': aluRegistrationCode,
      'website': website,
      'foundedYear': foundedYear,
      'teamSize': teamSize,
      'logoUrl': logoUrl,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  static Startup fromMap(Map<String, dynamic> map) {
    return Startup(
      id: map['id'] as String,
      ownerId: map['ownerId'] as String,
      name: map['name'] as String? ?? '',
      tagline: map['tagline'] as String? ?? '',
      description: map['description'] as String? ?? '',
      sector: map['sector'] as String? ?? '',
      verificationStatus: VerificationStatus.fromName(
        map['verificationStatus'] as String? ?? 'pending',
      ),
      aluRegistrationCode: map['aluRegistrationCode'] as String? ?? '',
      website: map['website'] as String? ?? '',
      foundedYear: (map['foundedYear'] as num?)?.toInt() ?? 0,
      teamSize: (map['teamSize'] as num?)?.toInt() ?? 0,
      logoUrl: map['logoUrl'] as String?,
      createdAt: _parseDate(map['createdAt']),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
