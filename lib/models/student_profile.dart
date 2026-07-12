class StudentProfile {
  const StudentProfile({
    required this.userId,
    required this.program,
    required this.graduationYear,
    required this.bio,
    required this.skills,
    required this.portfolioUrl,
    required this.bookmarkedOpportunityIds,
  });

  final String userId;
  final String program;
  final int graduationYear;
  final String bio;
  final List<String> skills;
  final String portfolioUrl;
  final List<String> bookmarkedOpportunityIds;

  bool hasBookmarked(String opportunityId) {
    return bookmarkedOpportunityIds.contains(opportunityId);
  }

  StudentProfile copyWith({
    String? program,
    int? graduationYear,
    String? bio,
    List<String>? skills,
    String? portfolioUrl,
    List<String>? bookmarkedOpportunityIds,
  }) {
    return StudentProfile(
      userId: userId,
      program: program ?? this.program,
      graduationYear: graduationYear ?? this.graduationYear,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      portfolioUrl: portfolioUrl ?? this.portfolioUrl,
      bookmarkedOpportunityIds:
          bookmarkedOpportunityIds ?? this.bookmarkedOpportunityIds,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'userId': userId,
      'program': program,
      'graduationYear': graduationYear,
      'bio': bio,
      'skills': skills,
      'portfolioUrl': portfolioUrl,
      'bookmarkedOpportunityIds': bookmarkedOpportunityIds,
    };
  }

  static StudentProfile fromMap(Map<String, dynamic> map) {
    return StudentProfile(
      userId: map['userId'] as String,
      program: map['program'] as String? ?? '',
      graduationYear: (map['graduationYear'] as num?)?.toInt() ?? 0,
      bio: map['bio'] as String? ?? '',
      skills: _stringList(map['skills']),
      portfolioUrl: map['portfolioUrl'] as String? ?? '',
      bookmarkedOpportunityIds: _stringList(map['bookmarkedOpportunityIds']),
    );
  }

  static List<String> _stringList(Object? value) {
    if (value is List<dynamic>) {
      return value.map((Object? item) => item.toString()).toList();
    }
    return <String>[];
  }
}
