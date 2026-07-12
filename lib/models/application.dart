import 'package:catalyst/models/enums.dart';

class Application {
  const Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupId,
    required this.startupName,
    required this.studentId,
    required this.studentName,
    required this.studentHeadline,
    required this.coverNote,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String startupId;
  final String startupName;
  final String studentId;
  final String studentName;
  final String studentHeadline;
  final String coverNote;
  final ApplicationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  Application copyWith({
    ApplicationStatus? status,
    String? coverNote,
    DateTime? updatedAt,
  }) {
    return Application(
      id: id,
      opportunityId: opportunityId,
      opportunityTitle: opportunityTitle,
      startupId: startupId,
      startupName: startupName,
      studentId: studentId,
      studentName: studentName,
      studentHeadline: studentHeadline,
      coverNote: coverNote ?? this.coverNote,
      status: status ?? this.status,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'startupId': startupId,
      'startupName': startupName,
      'studentId': studentId,
      'studentName': studentName,
      'studentHeadline': studentHeadline,
      'coverNote': coverNote,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static Application fromMap(Map<String, dynamic> map) {
    return Application(
      id: map['id'] as String,
      opportunityId: map['opportunityId'] as String,
      opportunityTitle: map['opportunityTitle'] as String? ?? '',
      startupId: map['startupId'] as String,
      startupName: map['startupName'] as String? ?? '',
      studentId: map['studentId'] as String,
      studentName: map['studentName'] as String? ?? '',
      studentHeadline: map['studentHeadline'] as String? ?? '',
      coverNote: map['coverNote'] as String? ?? '',
      status: ApplicationStatus.fromName(
        map['status'] as String? ?? 'submitted',
      ),
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(map['updatedAt']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? value) {
    if (value is String) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
