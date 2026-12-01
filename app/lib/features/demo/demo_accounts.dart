import '../../core/data/models.dart';

/// The seeded demo logins (supabase/seed.sql). Used only by the role switcher,
/// which exists only in builds made with --dart-define=DEMO=true. The shared
/// password is passed at build time (DEMO_PASSWORD), never kept in source.
class DemoAccount {
  const DemoAccount(this.email, this.role, this.where);
  final String email;
  final AppRole role;
  final String where;
}

const List<DemoAccount> demoAccounts = [
  DemoAccount('member.demo@example.org', AppRole.member, 'Maua Central'),
  DemoAccount('memberb.demo@example.org', AppRole.member, 'Meru Central'),
  DemoAccount('clerk.demo@example.org', AppRole.clerk, 'Maua Central'),
  DemoAccount('treasurer.demo@example.org', AppRole.treasurer, 'Maua Central'),
  DemoAccount('elder.demo@example.org', AppRole.elder, 'Maua Central'),
  DemoAccount('deacon.demo@example.org', AppRole.deacon, 'Maua Central'),
  DemoAccount('deptleader.demo@example.org', AppRole.departmentLeader, 'Maua Central · Publishing'),
  DemoAccount('choir.demo@example.org', AppRole.choirLeader, 'Maua Central'),
  DemoAccount('youth.demo@example.org', AppRole.youthDirector, 'Maua Central'),
  DemoAccount('le.demo@example.org', AppRole.literatureEvangelist, 'Kilima Field'),
  DemoAccount('pastor.demo@example.org', AppRole.pastor, 'Maua District'),
  DemoAccount('director.demo@example.org', AppRole.fieldDirector, 'Kilima Field'),
  DemoAccount('fieldadmin.demo@example.org', AppRole.fieldAdmin, 'Kilima Field'),
  DemoAccount('auditor.demo@example.org', AppRole.auditor, 'Kilima Field'),
  DemoAccount('superadmin.demo@example.org', AppRole.superAdmin, 'Mlima Union'),
];
