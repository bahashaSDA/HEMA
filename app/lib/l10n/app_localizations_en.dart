// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hema';

  @override
  String get tagline => 'Your church, together';

  @override
  String get navHome => 'Home';

  @override
  String get navSpaces => 'Spaces';

  @override
  String get navAsk => 'Ask';

  @override
  String get navEvents => 'Events';

  @override
  String get navMe => 'Me';

  @override
  String get navWork => 'Work';

  @override
  String get micLabel => 'Ask Hema by voice';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Good afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Good evening, $name';
  }

  @override
  String get greetingVisitor => 'Welcome to Hema';

  @override
  String get visitorBanner =>
      'You are browsing as a visitor. Sign in to see your church.';

  @override
  String sabbathBeginsAt(String day, String time) {
    return 'Sabbath begins $day at $time';
  }

  @override
  String sabbathNow(String time) {
    return 'Happy Sabbath! It ends at $time';
  }

  @override
  String sunsetAt(String place) {
    return 'Sunset at $place';
  }

  @override
  String get yourChurch => 'Your church';

  @override
  String get noHomeChurch => 'Choose your home church to see its programme.';

  @override
  String get serviceTimes => 'Service times';

  @override
  String get sabbathSchool => 'Sabbath School';

  @override
  String get divineService => 'Divine service';

  @override
  String get afternoonProgram => 'Afternoon';

  @override
  String get callChurch => 'Call the church';

  @override
  String get giveTitle => 'Give';

  @override
  String get giveBody => 'Tithe and offerings, gathered the Hema way.';

  @override
  String get giveSoon =>
      'Giving opens in Hema soon. Your fruits are almost ready.';

  @override
  String get quickLinks => 'For you';

  @override
  String get directoryTitle => 'Find a church';

  @override
  String get searchChurches => 'Search by church or town';

  @override
  String get noChurchesFound => 'No churches match that search.';

  @override
  String get spacesSoonTitle => 'Spaces are coming';

  @override
  String get spacesSoonBody =>
      'Church, choir and group spaces with chat arrive in the next update.';

  @override
  String get askTitle => 'Ask Hema';

  @override
  String get askHint => 'Hold the gold button and ask in English or Swahili.';

  @override
  String get askSoonTitle => 'The Hema assistant is learning';

  @override
  String get askSoonBody =>
      'Soon you can ask about the Bible, the Church Manual and your church, by voice or text, with sources.';

  @override
  String get eventsTitle => 'Events';

  @override
  String get eventsSoonTitle => 'No events yet';

  @override
  String get eventsSoonBody =>
      'Camp meetings, concerts and youth events will appear here with tickets.';

  @override
  String get meTitle => 'Me';

  @override
  String get myRoles => 'My roles';

  @override
  String get noRoles => 'You have no roles yet.';

  @override
  String termUntil(String date) {
    return 'Until $date';
  }

  @override
  String get termOpen => 'No end date';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get swahili => 'Kiswahili';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockBody =>
      'Ask for your fingerprint or phone PIN when Hema opens.';

  @override
  String get appLockUnavailable =>
      'Set up a screen lock on this phone to use app lock.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutConfirm => 'Sign out of Hema on this phone?';

  @override
  String get cancel => 'Cancel';

  @override
  String get privacyNote =>
      'Hema keeps your data in your church\'s own system. It is never sold or shared.';

  @override
  String get workTitle => 'Work';

  @override
  String get inMyCare => 'In my care';

  @override
  String get register => 'Member register';

  @override
  String registerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
      zero: 'No members',
    );
    return '$_temp0';
  }

  @override
  String get registerEmpty => 'No register entries you can see.';

  @override
  String get searchMembers => 'Search members';

  @override
  String get statusMember => 'Member';

  @override
  String get statusInterest => 'Interest';

  @override
  String get statusOther => 'Not active';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get haveAccount => 'I already have an account';

  @override
  String get noAccount => 'New to Hema? Create an account';

  @override
  String get continueAsVisitor => 'Look around as a visitor';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full name';

  @override
  String get chooseChurch => 'Home church';

  @override
  String get chooseChurchHint => 'Pick your home church';

  @override
  String get passwordRule =>
      'At least 10 characters, with upper and lower case letters and a number.';

  @override
  String get consent =>
      'I agree that my church may keep my details in Hema to serve me.';

  @override
  String get consentRequired => 'Please agree to continue.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get emailInvalid => 'Enter a valid email';

  @override
  String get checkEmail =>
      'Account created. Check your email to confirm it, then sign in.';

  @override
  String get errorAuth => 'That email and password do not match.';

  @override
  String get errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get errorTooMany => 'Too many attempts. Wait a minute and try again.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get retry => 'Try again';

  @override
  String get lockedTitle => 'Hema is locked';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock Hema';

  @override
  String get demoSwitcher => 'Demo: switch role';

  @override
  String get demoSwitcherBody =>
      'Signs in as a demo account. Only shown in demo builds.';

  @override
  String get visitorSignedOut => 'Visitor (signed out)';

  @override
  String get roleVisitor => 'Visitor';

  @override
  String get roleMember => 'Member';

  @override
  String get roleDepartmentLeader => 'Department leader';

  @override
  String get roleChoirLeader => 'Choir leader';

  @override
  String get roleYouthDirector => 'Youth director';

  @override
  String get roleElder => 'Elder';

  @override
  String get roleDeacon => 'Deacon';

  @override
  String get roleClerk => 'Clerk';

  @override
  String get roleTreasurer => 'Treasurer';

  @override
  String get roleLiteratureEvangelist => 'Literature evangelist';

  @override
  String get rolePastor => 'Pastor';

  @override
  String get roleFieldDirector => 'Field director';

  @override
  String get roleFieldAdmin => 'Field administrator';

  @override
  String get roleAuditor => 'Auditor';

  @override
  String get roleSuperAdmin => 'Super admin';
}
