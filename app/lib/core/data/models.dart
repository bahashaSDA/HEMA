/// Plain data classes for Sprint 1 tables. Parsing is defensive: a missing or
/// odd field never crashes the app, it just shows less.
library;

enum OrgType { union, field, district, church, company }

enum AppRole {
  visitor,
  member,
  departmentLeader,
  choirLeader,
  youthDirector,
  elder,
  deacon,
  clerk,
  treasurer,
  literatureEvangelist,
  pastor,
  fieldDirector,
  fieldAdmin,
  auditor,
  superAdmin;

  /// The database enum value (snake_case).
  String get db => switch (this) {
        departmentLeader => 'department_leader',
        choirLeader => 'choir_leader',
        youthDirector => 'youth_director',
        literatureEvangelist => 'literature_evangelist',
        fieldDirector => 'field_director',
        fieldAdmin => 'field_admin',
        superAdmin => 'super_admin',
        _ => name,
      };

  static AppRole? fromDb(String? v) {
    for (final r in AppRole.values) {
      if (r.db == v) return r;
    }
    return null;
  }

  /// Roles that get the Work tab.
  bool get isLeader => this != member && this != visitor;
}

String? _s(Object? v) => v is String && v.isNotEmpty ? v : null;
double? _d(Object? v) => v is num ? v.toDouble() : (v is String ? double.tryParse(v) : null);
DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

class Organization {
  const Organization({
    required this.id,
    required this.type,
    required this.name,
    required this.code,
    this.parentId,
    this.latitude,
    this.longitude,
    this.phone,
    this.serviceTimes = const {},
  });

  final String id;
  final String? parentId;
  final OrgType type;
  final String name;
  final String code;
  final double? latitude;
  final double? longitude;
  final String? phone;
  final Map<String, String> serviceTimes;

  bool get isCongregation => type == OrgType.church || type == OrgType.company;

  factory Organization.fromJson(Map<String, dynamic> j) {
    final st = j['service_times'];
    return Organization(
      id: j['id'] as String,
      parentId: _s(j['parent_id']),
      type: OrgType.values.firstWhere((t) => t.name == j['type'], orElse: () => OrgType.church),
      name: (j['name'] as String?) ?? '',
      code: (j['code'] as String?) ?? '',
      latitude: _d(j['latitude']),
      longitude: _d(j['longitude']),
      phone: _s(j['phone']),
      serviceTimes: st is Map
          ? {for (final e in st.entries) e.key.toString(): e.value.toString()}
          : const {},
    );
  }
}

class Profile {
  const Profile({required this.id, required this.fullName, required this.language, this.phone, this.homeOrgId});

  final String id;
  final String fullName;
  final String language;
  final String? phone;
  final String? homeOrgId;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    // Skip a title such as "Pst." so the greeting uses the name.
    return parts.first.endsWith('.') && parts.length > 1 ? parts[1] : parts.first;
  }

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'] as String,
        fullName: (j['full_name'] as String?) ?? '',
        language: (j['language'] as String?) ?? 'en',
        phone: _s(j['phone']),
        homeOrgId: _s(j['home_org_id']),
      );
}

class RoleAssignment {
  const RoleAssignment({
    required this.id,
    required this.orgId,
    required this.role,
    required this.termStart,
    this.department,
    this.termEnd,
  });

  final String id;
  final String orgId;
  final AppRole role;
  final String? department;
  final DateTime termStart;
  final DateTime? termEnd;

  /// Mirrors the database rule. The server is the real gate; this only decides
  /// what to show.
  bool isActiveOn(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return !termStart.isAfter(d) && (termEnd == null || !termEnd!.isBefore(d));
  }

  static RoleAssignment? tryParse(Map<String, dynamic> j) {
    final role = AppRole.fromDb(j['role'] as String?);
    final start = _date(j['term_start']);
    if (role == null || start == null) return null;
    return RoleAssignment(
      id: j['id'] as String,
      orgId: j['org_id'] as String,
      role: role,
      department: _s(j['department']),
      termStart: start,
      termEnd: _date(j['term_end']),
    );
  }
}

enum MemberStatus { member, interest, transferredOut, deceased, removed }

class Member {
  const Member({required this.id, required this.orgId, required this.fullName, required this.status, this.phone});

  final String id;
  final String orgId;
  final String fullName;
  final String? phone;
  final MemberStatus status;

  factory Member.fromJson(Map<String, dynamic> j) => Member(
        id: j['id'] as String,
        orgId: j['org_id'] as String,
        fullName: (j['full_name'] as String?) ?? '',
        phone: _s(j['phone']),
        status: switch (j['status']) {
          'member' => MemberStatus.member,
          'interest' => MemberStatus.interest,
          'transferred_out' => MemberStatus.transferredOut,
          'deceased' => MemberStatus.deceased,
          _ => MemberStatus.removed,
        },
      );
}
