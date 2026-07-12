import 'package:catalyst/models/enums.dart';

class Opportunity {
  const Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    required this.title,
    required this.summary,
    required this.description,
    required this.category,
    required this.requiredSkills,
    required this.workMode,
    required this.commitment,
    required this.location,
    required this.isPaid,
    required this.stipend,
    required this.positions,
    required this.status,
    required this.deadline,
    required this.createdAt,
  });

  final String id;
  final String startupId;
  final String startupName;
  final String title;
  final String summary;
  final String description;
  final RoleCategory category;
  final List<String> requiredSkills;
  final WorkMode workMode;
  final CommitmentType commitment;
  final String location;
  final bool isPaid;
  final String stipend;
  final int positions;
  final OpportunityStatus status;
  final DateTime deadline;
  final DateTime createdAt;

  bool get isOpen => status == OpportunityStatus.open;
  bool get isExpired => DateTime.now().isAfter(deadline);

  int matchScore(List<String> studentSkills) {
    if (requiredSkills.isEmpty) {
      return 0;
    }
    final Set<String> normalizedStudentSkills = studentSkills
        .map((String skill) => skill.toLowerCase().trim())
        .toSet();
    int matches = 0;
    for (final String skill in requiredSkills) {
      if (normalizedStudentSkills.contains(skill.toLowerCase().trim())) {
        matches += 1;
      }
    }
    return ((matches / requiredSkills.length) * 100).round();
  }

  Opportunity copyWith({
    String? title,
    String? summary,
    String? description,
    RoleCategory? category,
    List<String>? requiredSkills,
    WorkMode? workMode,
    CommitmentType? commitment,
    String? location,
    bool? isPaid,
    String? stipend,
    int? positions,
    OpportunityStatus? status,
    DateTime? deadline,
  }) {
    return Opportunity(
      id: id,
      startupId: startupId,
      startupName: startupName,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      description: description ?? this.description,
      category: category ?? this.category,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      workMode: workMode ?? this.workMode,
      commitment: commitment ?? this.commitment,
      location: location ?? this.location,
      isPaid: isPaid ?? this.isPaid,
      stipend: stipend ?? this.stipend,
      positions: positions ?? this.positions,
      status: status ?? this.status,
      deadline: deadline ?? this.deadline,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'startupId': startupId,
      'startupName': startupName,
      'title': title,
      'summary': summary,
      'description': description,
      'category': category.name,
      'requiredSkills': requiredSkills,
      'workMode': workMode.name,
      'commitment': commitment.name,
      'location': location,
      'isPaid': isPaid,
      'stipend': stipend,
      'positions': positions,
      'status': status.name,
      'deadline': deadline.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  static Opportunity fromMap(Map<String, dynamic> map) {
    return Opportunity(
      id: map['id'] as String,
      startupId: map['startupId'] as String,
      startupName: map['startupName'] as String? ?? '',
      title: map['title'] as String? ?? '',
      summary: map['summary'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: RoleCategory.fromName(map['category'] as String? ?? 'software'),
      requiredSkills: _stringList(map['requiredSkills']),
      workMode: WorkMode.fromName(map['workMode'] as String? ?? 'remote'),
      commitment: CommitmentType.fromName(
        map['commitment'] as String? ?? 'partTime',
      ),
      location: map['location'] as String? ?? '',
      isPaid: map['isPaid'] as bool? ?? false,
      stipend: map['stipend'] as String? ?? '',
      positions: (map['positions'] as num?)?.toInt() ?? 1,
      status: OpportunityStatus.fromName(map['status'] as String? ?? 'open'),
      deadline:
          _parseDate(map['deadline']) ??
          DateTime.now().add(const Duration(days: 30)),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is List<dynamic>) {
      return value.map((Object? item) => item.toString()).toList();
    }
    return <String>[];
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
