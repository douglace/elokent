import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Elokent'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In fr, this message translates to:
  /// **'Parle. Ose. Progresse.'**
  String get appTagline;

  /// No description provided for @navToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get navToday;

  /// No description provided for @navAcademy.
  ///
  /// In fr, this message translates to:
  /// **'Académie'**
  String get navAcademy;

  /// No description provided for @navStudio.
  ///
  /// In fr, this message translates to:
  /// **'Studio'**
  String get navStudio;

  /// No description provided for @navTraining.
  ///
  /// In fr, this message translates to:
  /// **'Entraînement'**
  String get navTraining;

  /// No description provided for @navProgress.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get navProgress;

  /// No description provided for @levelBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Débutant'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'Intermédiaire'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In fr, this message translates to:
  /// **'Avancé'**
  String get levelAdvanced;

  /// No description provided for @levelExpert.
  ///
  /// In fr, this message translates to:
  /// **'Expert'**
  String get levelExpert;

  /// No description provided for @homeDailyRoutineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Routine 5 minutes'**
  String get homeDailyRoutineTitle;

  /// No description provided for @homeDailyRoutineSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ton objectif quotidien : {minutes} min de pratique orale.'**
  String homeDailyRoutineSubtitle(int minutes);

  /// No description provided for @homeQuoteOfTheDay.
  ///
  /// In fr, this message translates to:
  /// **'Citation du jour'**
  String get homeQuoteOfTheDay;

  /// No description provided for @homeStartSession.
  ///
  /// In fr, this message translates to:
  /// **'Commencer ma séance'**
  String get homeStartSession;

  /// No description provided for @academyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Académie'**
  String get academyTitle;

  /// No description provided for @academySpeechesTab.
  ///
  /// In fr, this message translates to:
  /// **'Discours'**
  String get academySpeechesTab;

  /// No description provided for @academyCultureTab.
  ///
  /// In fr, this message translates to:
  /// **'Citations & Astuces'**
  String get academyCultureTab;

  /// No description provided for @studioTitle.
  ///
  /// In fr, this message translates to:
  /// **'Studio'**
  String get studioTitle;

  /// No description provided for @studioSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Rédige, importe et répète tes propres discours au téléprompteur.'**
  String get studioSubtitle;

  /// No description provided for @studioOpenTeleprompter.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le téléprompteur'**
  String get studioOpenTeleprompter;

  /// No description provided for @trainingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Entraînement'**
  String get trainingTitle;

  /// No description provided for @exercisesTongueTwisters.
  ///
  /// In fr, this message translates to:
  /// **'Virelangues & Diction'**
  String get exercisesTongueTwisters;

  /// No description provided for @exercisesBreathing.
  ///
  /// In fr, this message translates to:
  /// **'Respiration & Souffle'**
  String get exercisesBreathing;

  /// No description provided for @exercisesImprovisation.
  ///
  /// In fr, this message translates to:
  /// **'Improvisation chronométrée'**
  String get exercisesImprovisation;

  /// No description provided for @progressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Progression'**
  String get progressTitle;

  /// No description provided for @teleprompterPlay.
  ///
  /// In fr, this message translates to:
  /// **'Lecture'**
  String get teleprompterPlay;

  /// No description provided for @teleprompterPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get teleprompterPause;

  /// No description provided for @teleprompterReset.
  ///
  /// In fr, this message translates to:
  /// **'Recommencer'**
  String get teleprompterReset;

  /// No description provided for @teleprompterMarkers.
  ///
  /// In fr, this message translates to:
  /// **'Repères'**
  String get teleprompterMarkers;

  /// No description provided for @teleprompterWpmLabel.
  ///
  /// In fr, this message translates to:
  /// **'{wpm} MPM'**
  String teleprompterWpmLabel(int wpm);

  /// No description provided for @onboardingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans Elokent'**
  String get onboardingTitle;

  /// No description provided for @onboardingIntro.
  ///
  /// In fr, this message translates to:
  /// **'Choisis comment tu veux t’entraîner à prendre la parole.'**
  String get onboardingIntro;

  /// No description provided for @onboardingGoal.
  ///
  /// In fr, this message translates to:
  /// **'Ton objectif'**
  String get onboardingGoal;

  /// No description provided for @onboardingGoalGeneral.
  ///
  /// In fr, this message translates to:
  /// **'Mieux m’exprimer'**
  String get onboardingGoalGeneral;

  /// No description provided for @onboardingGoalConfidence.
  ///
  /// In fr, this message translates to:
  /// **'Parler avec confiance'**
  String get onboardingGoalConfidence;

  /// No description provided for @onboardingGoalDiction.
  ///
  /// In fr, this message translates to:
  /// **'Améliorer ma diction'**
  String get onboardingGoalDiction;

  /// No description provided for @onboardingGoalSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Préparer une prise de parole'**
  String get onboardingGoalSpeech;

  /// No description provided for @onboardingLevel.
  ///
  /// In fr, this message translates to:
  /// **'Ton niveau'**
  String get onboardingLevel;

  /// No description provided for @onboardingBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Débutant'**
  String get onboardingBeginner;

  /// No description provided for @onboardingIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'Intermédiaire'**
  String get onboardingIntermediate;

  /// No description provided for @onboardingDuration.
  ///
  /// In fr, this message translates to:
  /// **'Ton objectif quotidien'**
  String get onboardingDuration;

  /// No description provided for @onboardingGuest.
  ///
  /// In fr, this message translates to:
  /// **'Continuer sans compte'**
  String get onboardingGuest;

  /// No description provided for @onboardingLocalNote.
  ///
  /// In fr, this message translates to:
  /// **'Tes préférences sont enregistrées sur cet appareil.'**
  String get onboardingLocalNote;

  /// No description provided for @onboardingStorageError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’accéder à tes préférences locales.'**
  String get onboardingStorageError;

  /// No description provided for @onboardingSaveError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’enregistrer tes préférences. Réessaie.'**
  String get onboardingSaveError;

  /// No description provided for @onboardingRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get onboardingRetry;

  /// No description provided for @onboardingMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String onboardingMinutes(int minutes);

  /// No description provided for @onboardingStorageInUse.
  ///
  /// In fr, this message translates to:
  /// **'Elokent est ouvert dans un autre onglet. Ferme cet onglet, puis réessaie.'**
  String get onboardingStorageInUse;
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
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
