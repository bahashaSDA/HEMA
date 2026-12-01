import '../../l10n/app_localizations.dart';
import 'auth_repository.dart';

String authFailureText(AppLocalizations l, Object error) {
  final reason = error is AuthFailureException ? error.reason : AuthFailure.unknown;
  return switch (reason) {
    AuthFailure.badCredentials => l.errorAuth,
    AuthFailure.network => l.errorNetwork,
    AuthFailure.tooManyAttempts => l.errorTooMany,
    AuthFailure.weakPassword => l.passwordRule,
    AuthFailure.unknown => l.errorGeneric,
  };
}
