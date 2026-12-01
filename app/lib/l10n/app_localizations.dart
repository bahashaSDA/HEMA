import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_sw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('sw'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Hema'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Your church, together'**
  String get tagline;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSpaces.
  ///
  /// In en, this message translates to:
  /// **'Spaces'**
  String get navSpaces;

  /// No description provided for @navAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get navAsk;

  /// No description provided for @navEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get navEvents;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @navWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get navWork;

  /// No description provided for @micLabel.
  ///
  /// In en, this message translates to:
  /// **'Ask Hema by voice'**
  String get micLabel;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @greetingVisitor.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Hema'**
  String get greetingVisitor;

  /// No description provided for @visitorBanner.
  ///
  /// In en, this message translates to:
  /// **'You are browsing as a visitor. Sign in to see your church.'**
  String get visitorBanner;

  /// No description provided for @sabbathBeginsAt.
  ///
  /// In en, this message translates to:
  /// **'Sabbath begins {day} at {time}'**
  String sabbathBeginsAt(String day, String time);

  /// No description provided for @sabbathNow.
  ///
  /// In en, this message translates to:
  /// **'Happy Sabbath! It ends at {time}'**
  String sabbathNow(String time);

  /// No description provided for @sunsetAt.
  ///
  /// In en, this message translates to:
  /// **'Sunset at {place}'**
  String sunsetAt(String place);

  /// No description provided for @yourChurch.
  ///
  /// In en, this message translates to:
  /// **'Your church'**
  String get yourChurch;

  /// No description provided for @noHomeChurch.
  ///
  /// In en, this message translates to:
  /// **'Choose your home church to see its programme.'**
  String get noHomeChurch;

  /// No description provided for @serviceTimes.
  ///
  /// In en, this message translates to:
  /// **'Service times'**
  String get serviceTimes;

  /// No description provided for @sabbathSchool.
  ///
  /// In en, this message translates to:
  /// **'Sabbath School'**
  String get sabbathSchool;

  /// No description provided for @divineService.
  ///
  /// In en, this message translates to:
  /// **'Divine service'**
  String get divineService;

  /// No description provided for @afternoonProgram.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get afternoonProgram;

  /// No description provided for @callChurch.
  ///
  /// In en, this message translates to:
  /// **'Call the church'**
  String get callChurch;

  /// No description provided for @giveTitle.
  ///
  /// In en, this message translates to:
  /// **'Give'**
  String get giveTitle;

  /// No description provided for @giveBody.
  ///
  /// In en, this message translates to:
  /// **'Tithe and offerings, gathered the Hema way.'**
  String get giveBody;

  /// No description provided for @giveSoon.
  ///
  /// In en, this message translates to:
  /// **'Giving opens in Hema soon. Your fruits are almost ready.'**
  String get giveSoon;

  /// No description provided for @quickLinks.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get quickLinks;

  /// No description provided for @directoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Find a church'**
  String get directoryTitle;

  /// No description provided for @searchChurches.
  ///
  /// In en, this message translates to:
  /// **'Search by church or town'**
  String get searchChurches;

  /// No description provided for @noChurchesFound.
  ///
  /// In en, this message translates to:
  /// **'No churches match that search.'**
  String get noChurchesFound;

  /// No description provided for @spacesSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'Spaces are coming'**
  String get spacesSoonTitle;

  /// No description provided for @spacesSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Church, choir and group spaces with chat arrive in the next update.'**
  String get spacesSoonBody;

  /// No description provided for @askTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask Hema'**
  String get askTitle;

  /// No description provided for @askHint.
  ///
  /// In en, this message translates to:
  /// **'Hold the gold button and ask in English or Swahili.'**
  String get askHint;

  /// No description provided for @askSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'The Hema assistant is learning'**
  String get askSoonTitle;

  /// No description provided for @askSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Soon you can ask about the Bible, the Church Manual and your church, by voice or text, with sources.'**
  String get askSoonBody;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get eventsTitle;

  /// No description provided for @eventsSoonTitle.
  ///
  /// In en, this message translates to:
  /// **'No events yet'**
  String get eventsSoonTitle;

  /// No description provided for @eventsSoonBody.
  ///
  /// In en, this message translates to:
  /// **'Camp meetings, concerts and youth events will appear here with tickets.'**
  String get eventsSoonBody;

  /// No description provided for @meTitle.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get meTitle;

  /// No description provided for @myRoles.
  ///
  /// In en, this message translates to:
  /// **'My roles'**
  String get myRoles;

  /// No description provided for @noRoles.
  ///
  /// In en, this message translates to:
  /// **'You have no roles yet.'**
  String get noRoles;

  /// No description provided for @termUntil.
  ///
  /// In en, this message translates to:
  /// **'Until {date}'**
  String termUntil(String date);

  /// No description provided for @termOpen.
  ///
  /// In en, this message translates to:
  /// **'No end date'**
  String get termOpen;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @swahili.
  ///
  /// In en, this message translates to:
  /// **'Kiswahili'**
  String get swahili;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockBody.
  ///
  /// In en, this message translates to:
  /// **'Ask for your fingerprint or phone PIN when Hema opens.'**
  String get appLockBody;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock on this phone to use app lock.'**
  String get appLockUnavailable;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of Hema on this phone?'**
  String get signOutConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Hema keeps your data in your church\'s own system. It is never sold or shared.'**
  String get privacyNote;

  /// No description provided for @workTitle.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get workTitle;

  /// No description provided for @inMyCare.
  ///
  /// In en, this message translates to:
  /// **'In my care'**
  String get inMyCare;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Member register'**
  String get register;

  /// No description provided for @registerCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No members} =1{1 member} other{{count} members}}'**
  String registerCount(int count);

  /// No description provided for @registerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No register entries you can see.'**
  String get registerEmpty;

  /// No description provided for @searchMembers.
  ///
  /// In en, this message translates to:
  /// **'Search members'**
  String get searchMembers;

  /// No description provided for @statusMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get statusMember;

  /// No description provided for @statusInterest.
  ///
  /// In en, this message translates to:
  /// **'Interest'**
  String get statusInterest;

  /// No description provided for @statusOther.
  ///
  /// In en, this message translates to:
  /// **'Not active'**
  String get statusOther;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get haveAccount;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'New to Hema? Create an account'**
  String get noAccount;

  /// No description provided for @continueAsVisitor.
  ///
  /// In en, this message translates to:
  /// **'Look around as a visitor'**
  String get continueAsVisitor;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @chooseChurch.
  ///
  /// In en, this message translates to:
  /// **'Home church'**
  String get chooseChurch;

  /// No description provided for @chooseChurchHint.
  ///
  /// In en, this message translates to:
  /// **'Pick your home church'**
  String get chooseChurchHint;

  /// No description provided for @passwordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters, with upper and lower case letters and a number.'**
  String get passwordRule;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'I agree that my church may keep my details in Hema to serve me.'**
  String get consent;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Please agree to continue.'**
  String get consentRequired;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get emailInvalid;

  /// No description provided for @checkEmail.
  ///
  /// In en, this message translates to:
  /// **'Account created. Check your email to confirm it, then sign in.'**
  String get checkEmail;

  /// No description provided for @errorAuth.
  ///
  /// In en, this message translates to:
  /// **'That email and password do not match.'**
  String get errorAuth;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNetwork;

  /// No description provided for @errorTooMany.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get errorTooMany;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @lockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Hema is locked'**
  String get lockedTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Hema'**
  String get unlockReason;

  /// No description provided for @demoSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Demo: switch role'**
  String get demoSwitcher;

  /// No description provided for @demoSwitcherBody.
  ///
  /// In en, this message translates to:
  /// **'Signs in as a demo account. Only shown in demo builds.'**
  String get demoSwitcherBody;

  /// No description provided for @visitorSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Visitor (signed out)'**
  String get visitorSignedOut;

  /// No description provided for @roleVisitor.
  ///
  /// In en, this message translates to:
  /// **'Visitor'**
  String get roleVisitor;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @roleDepartmentLeader.
  ///
  /// In en, this message translates to:
  /// **'Department leader'**
  String get roleDepartmentLeader;

  /// No description provided for @roleChoirLeader.
  ///
  /// In en, this message translates to:
  /// **'Choir leader'**
  String get roleChoirLeader;

  /// No description provided for @roleYouthDirector.
  ///
  /// In en, this message translates to:
  /// **'Youth director'**
  String get roleYouthDirector;

  /// No description provided for @roleElder.
  ///
  /// In en, this message translates to:
  /// **'Elder'**
  String get roleElder;

  /// No description provided for @roleDeacon.
  ///
  /// In en, this message translates to:
  /// **'Deacon'**
  String get roleDeacon;

  /// No description provided for @roleClerk.
  ///
  /// In en, this message translates to:
  /// **'Clerk'**
  String get roleClerk;

  /// No description provided for @roleTreasurer.
  ///
  /// In en, this message translates to:
  /// **'Treasurer'**
  String get roleTreasurer;

  /// No description provided for @roleLiteratureEvangelist.
  ///
  /// In en, this message translates to:
  /// **'Literature evangelist'**
  String get roleLiteratureEvangelist;

  /// No description provided for @rolePastor.
  ///
  /// In en, this message translates to:
  /// **'Pastor'**
  String get rolePastor;

  /// No description provided for @roleFieldDirector.
  ///
  /// In en, this message translates to:
  /// **'Field director'**
  String get roleFieldDirector;

  /// No description provided for @roleFieldAdmin.
  ///
  /// In en, this message translates to:
  /// **'Field administrator'**
  String get roleFieldAdmin;

  /// No description provided for @roleAuditor.
  ///
  /// In en, this message translates to:
  /// **'Auditor'**
  String get roleAuditor;

  /// No description provided for @roleSuperAdmin.
  ///
  /// In en, this message translates to:
  /// **'Super admin'**
  String get roleSuperAdmin;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
