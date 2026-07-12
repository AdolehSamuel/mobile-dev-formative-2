enum UserRole {
  student,
  startup;

  String get label {
    switch (this) {
      case UserRole.student:
        return 'Student';
      case UserRole.startup:
        return 'Startup';
    }
  }

  static UserRole fromName(String value) {
    return UserRole.values.firstWhere(
      (UserRole role) => role.name == value,
      orElse: () => UserRole.student,
    );
  }
}

enum VerificationStatus {
  pending,
  verified,
  rejected;

  String get label {
    switch (this) {
      case VerificationStatus.pending:
        return 'Pending review';
      case VerificationStatus.verified:
        return 'Verified';
      case VerificationStatus.rejected:
        return 'Rejected';
    }
  }

  static VerificationStatus fromName(String value) {
    return VerificationStatus.values.firstWhere(
      (VerificationStatus status) => status.name == value,
      orElse: () => VerificationStatus.pending,
    );
  }
}

enum RoleCategory {
  software,
  design,
  marketing,
  operations,
  research,
  businessAnalysis,
  contentCreation,
  communityManagement;

  String get label {
    switch (this) {
      case RoleCategory.software:
        return 'Software Development';
      case RoleCategory.design:
        return 'Design';
      case RoleCategory.marketing:
        return 'Marketing';
      case RoleCategory.operations:
        return 'Operations';
      case RoleCategory.research:
        return 'Research';
      case RoleCategory.businessAnalysis:
        return 'Business Analysis';
      case RoleCategory.contentCreation:
        return 'Content Creation';
      case RoleCategory.communityManagement:
        return 'Community Management';
    }
  }

  static RoleCategory fromName(String value) {
    return RoleCategory.values.firstWhere(
      (RoleCategory category) => category.name == value,
      orElse: () => RoleCategory.software,
    );
  }
}

enum WorkMode {
  remote,
  hybrid,
  onsite;

  String get label {
    switch (this) {
      case WorkMode.remote:
        return 'Remote';
      case WorkMode.hybrid:
        return 'Hybrid';
      case WorkMode.onsite:
        return 'On-site';
    }
  }

  static WorkMode fromName(String value) {
    return WorkMode.values.firstWhere(
      (WorkMode mode) => mode.name == value,
      orElse: () => WorkMode.remote,
    );
  }
}

enum CommitmentType {
  partTime,
  fullTime,
  project;

  String get label {
    switch (this) {
      case CommitmentType.partTime:
        return 'Part-time';
      case CommitmentType.fullTime:
        return 'Full-time';
      case CommitmentType.project:
        return 'Project-based';
    }
  }

  static CommitmentType fromName(String value) {
    return CommitmentType.values.firstWhere(
      (CommitmentType type) => type.name == value,
      orElse: () => CommitmentType.partTime,
    );
  }
}

enum OpportunityStatus {
  open,
  closed;

  String get label {
    switch (this) {
      case OpportunityStatus.open:
        return 'Open';
      case OpportunityStatus.closed:
        return 'Closed';
    }
  }

  static OpportunityStatus fromName(String value) {
    return OpportunityStatus.values.firstWhere(
      (OpportunityStatus status) => status.name == value,
      orElse: () => OpportunityStatus.open,
    );
  }
}

enum ApplicationStatus {
  submitted,
  underReview,
  shortlisted,
  accepted,
  rejected,
  withdrawn;

  String get label {
    switch (this) {
      case ApplicationStatus.submitted:
        return 'Submitted';
      case ApplicationStatus.underReview:
        return 'Under review';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.accepted:
        return 'Accepted';
      case ApplicationStatus.rejected:
        return 'Not selected';
      case ApplicationStatus.withdrawn:
        return 'Withdrawn';
    }
  }

  bool get isTerminal {
    return this == ApplicationStatus.accepted ||
        this == ApplicationStatus.rejected ||
        this == ApplicationStatus.withdrawn;
  }

  static ApplicationStatus fromName(String value) {
    return ApplicationStatus.values.firstWhere(
      (ApplicationStatus status) => status.name == value,
      orElse: () => ApplicationStatus.submitted,
    );
  }
}
