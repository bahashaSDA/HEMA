import '../../l10n/app_localizations.dart';
import 'models.dart';

String roleLabel(AppLocalizations l, AppRole r) => switch (r) {
      AppRole.visitor => l.roleVisitor,
      AppRole.member => l.roleMember,
      AppRole.departmentLeader => l.roleDepartmentLeader,
      AppRole.choirLeader => l.roleChoirLeader,
      AppRole.youthDirector => l.roleYouthDirector,
      AppRole.elder => l.roleElder,
      AppRole.deacon => l.roleDeacon,
      AppRole.clerk => l.roleClerk,
      AppRole.treasurer => l.roleTreasurer,
      AppRole.literatureEvangelist => l.roleLiteratureEvangelist,
      AppRole.pastor => l.rolePastor,
      AppRole.fieldDirector => l.roleFieldDirector,
      AppRole.fieldAdmin => l.roleFieldAdmin,
      AppRole.auditor => l.roleAuditor,
      AppRole.superAdmin => l.roleSuperAdmin,
    };
