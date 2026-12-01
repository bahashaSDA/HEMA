// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swahili (`sw`).
class AppLocalizationsSw extends AppLocalizations {
  AppLocalizationsSw([String locale = 'sw']) : super(locale);

  @override
  String get appTitle => 'Hema';

  @override
  String get tagline => 'Kanisa lako, pamoja';

  @override
  String get navHome => 'Nyumbani';

  @override
  String get navSpaces => 'Vikundi';

  @override
  String get navAsk => 'Uliza';

  @override
  String get navEvents => 'Matukio';

  @override
  String get navMe => 'Mimi';

  @override
  String get navWork => 'Kazi';

  @override
  String get micLabel => 'Uliza Hema kwa sauti';

  @override
  String greetingMorning(String name) {
    return 'Habari ya asubuhi, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Habari ya mchana, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Habari ya jioni, $name';
  }

  @override
  String get greetingVisitor => 'Karibu Hema';

  @override
  String get visitorBanner => 'Unatazama kama mgeni. Ingia uone kanisa lako.';

  @override
  String sabbathBeginsAt(String day, String time) {
    return 'Sabato inaanza $day saa $time';
  }

  @override
  String sabbathNow(String time) {
    return 'Sabato njema! Inaisha saa $time';
  }

  @override
  String sunsetAt(String place) {
    return 'Machweo ya jua $place';
  }

  @override
  String get yourChurch => 'Kanisa lako';

  @override
  String get noHomeChurch => 'Chagua kanisa lako la nyumbani uone ratiba yake.';

  @override
  String get serviceTimes => 'Saa za ibada';

  @override
  String get sabbathSchool => 'Shule ya Sabato';

  @override
  String get divineService => 'Ibada kuu';

  @override
  String get afternoonProgram => 'Mchana';

  @override
  String get callChurch => 'Piga simu kanisani';

  @override
  String get giveTitle => 'Toa';

  @override
  String get giveBody => 'Zaka na sadaka, kwa njia ya Hema.';

  @override
  String get giveSoon =>
      'Kutoa kupitia Hema kunakuja hivi karibuni. Matunda yako yako tayari karibu.';

  @override
  String get quickLinks => 'Kwa ajili yako';

  @override
  String get directoryTitle => 'Tafuta kanisa';

  @override
  String get searchChurches => 'Tafuta kwa jina la kanisa au mji';

  @override
  String get noChurchesFound => 'Hakuna kanisa linalolingana na utafutaji huo.';

  @override
  String get spacesSoonTitle => 'Vikundi vinakuja';

  @override
  String get spacesSoonBody =>
      'Vikundi vya kanisa, kwaya na vikundi vingine pamoja na mazungumzo vinakuja katika toleo lijalo.';

  @override
  String get askTitle => 'Uliza Hema';

  @override
  String get askHint =>
      'Shikilia kitufe cha dhahabu uulize kwa Kiingereza au Kiswahili.';

  @override
  String get askSoonTitle => 'Msaidizi wa Hema anajifunza';

  @override
  String get askSoonBody =>
      'Hivi karibuni utaweza kuuliza kuhusu Biblia, Mwongozo wa Kanisa na kanisa lako, kwa sauti au maandishi, pamoja na vyanzo.';

  @override
  String get eventsTitle => 'Matukio';

  @override
  String get eventsSoonTitle => 'Bado hakuna matukio';

  @override
  String get eventsSoonBody =>
      'Mikutano ya kambi, tamasha na matukio ya vijana yataonekana hapa pamoja na tiketi.';

  @override
  String get meTitle => 'Mimi';

  @override
  String get myRoles => 'Majukumu yangu';

  @override
  String get noRoles => 'Bado huna jukumu.';

  @override
  String termUntil(String date) {
    return 'Hadi $date';
  }

  @override
  String get termOpen => 'Bila tarehe ya mwisho';

  @override
  String get language => 'Lugha';

  @override
  String get english => 'English';

  @override
  String get swahili => 'Kiswahili';

  @override
  String get appLock => 'Kufuli ya programu';

  @override
  String get appLockBody =>
      'Omba alama ya kidole au PIN ya simu Hema inapofunguliwa.';

  @override
  String get appLockUnavailable =>
      'Weka kufuli ya skrini kwenye simu hii ili kutumia kufuli ya programu.';

  @override
  String get signOut => 'Toka';

  @override
  String get signOutConfirm => 'Toka kwenye Hema kwenye simu hii?';

  @override
  String get cancel => 'Ghairi';

  @override
  String get privacyNote =>
      'Hema huhifadhi taarifa zako katika mfumo wa kanisa lako. Haziuzwi wala kushirikiwa.';

  @override
  String get workTitle => 'Kazi';

  @override
  String get inMyCare => 'Chini ya uangalizi wangu';

  @override
  String get register => 'Rejista ya washiriki';

  @override
  String registerCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Washiriki $count',
      one: 'Mshiriki 1',
      zero: 'Hakuna washiriki',
    );
    return '$_temp0';
  }

  @override
  String get registerEmpty => 'Hakuna washiriki unaoweza kuona.';

  @override
  String get searchMembers => 'Tafuta washiriki';

  @override
  String get statusMember => 'Mshiriki';

  @override
  String get statusInterest => 'Mwenye nia';

  @override
  String get statusOther => 'Hayupo hai';

  @override
  String get signIn => 'Ingia';

  @override
  String get signUp => 'Fungua akaunti';

  @override
  String get haveAccount => 'Tayari nina akaunti';

  @override
  String get noAccount => 'Mgeni kwenye Hema? Fungua akaunti';

  @override
  String get continueAsVisitor => 'Tazama kama mgeni';

  @override
  String get email => 'Barua pepe';

  @override
  String get password => 'Nenosiri';

  @override
  String get fullName => 'Jina kamili';

  @override
  String get chooseChurch => 'Kanisa la nyumbani';

  @override
  String get chooseChurchHint => 'Chagua kanisa lako la nyumbani';

  @override
  String get passwordRule =>
      'Angalau herufi 10, zenye herufi kubwa na ndogo na tarakimu.';

  @override
  String get consent =>
      'Nakubali kanisa langu kuhifadhi taarifa zangu kwenye Hema ili kunihudumia.';

  @override
  String get consentRequired => 'Tafadhali kubali ili kuendelea.';

  @override
  String get fieldRequired => 'Inahitajika';

  @override
  String get emailInvalid => 'Weka barua pepe sahihi';

  @override
  String get checkEmail =>
      'Akaunti imefunguliwa. Angalia barua pepe yako kuithibitisha, kisha uingie.';

  @override
  String get errorAuth => 'Barua pepe na nenosiri havilingani.';

  @override
  String get errorNetwork => 'Hakuna mtandao. Angalia intaneti ujaribu tena.';

  @override
  String get errorTooMany =>
      'Majaribio mengi mno. Subiri dakika moja ujaribu tena.';

  @override
  String get errorGeneric => 'Kuna tatizo. Tafadhali jaribu tena.';

  @override
  String get retry => 'Jaribu tena';

  @override
  String get lockedTitle => 'Hema imefungwa';

  @override
  String get unlock => 'Fungua';

  @override
  String get unlockReason => 'Fungua Hema';

  @override
  String get demoSwitcher => 'Onyesho: badilisha jukumu';

  @override
  String get demoSwitcherBody =>
      'Huingia kama akaunti ya onyesho. Huonekana tu kwenye toleo la onyesho.';

  @override
  String get visitorSignedOut => 'Mgeni (hajaingia)';

  @override
  String get roleVisitor => 'Mgeni';

  @override
  String get roleMember => 'Mshiriki';

  @override
  String get roleDepartmentLeader => 'Kiongozi wa idara';

  @override
  String get roleChoirLeader => 'Kiongozi wa kwaya';

  @override
  String get roleYouthDirector => 'Mkurugenzi wa vijana';

  @override
  String get roleElder => 'Mzee wa kanisa';

  @override
  String get roleDeacon => 'Shemasi';

  @override
  String get roleClerk => 'Karani';

  @override
  String get roleTreasurer => 'Mweka hazina';

  @override
  String get roleLiteratureEvangelist => 'Mwinjilisti wa vitabu';

  @override
  String get rolePastor => 'Mchungaji';

  @override
  String get roleFieldDirector => 'Mkurugenzi wa jimbo';

  @override
  String get roleFieldAdmin => 'Msimamizi wa jimbo';

  @override
  String get roleAuditor => 'Mkaguzi';

  @override
  String get roleSuperAdmin => 'Msimamizi mkuu';
}
