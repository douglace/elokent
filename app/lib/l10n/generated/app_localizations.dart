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
  /// **'Gagner en confiance'**
  String get onboardingGoalConfidence;

  /// No description provided for @onboardingGoalDiction.
  ///
  /// In fr, this message translates to:
  /// **'Améliorer ma diction'**
  String get onboardingGoalDiction;

  /// No description provided for @onboardingGoalSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Préparer un discours'**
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

  /// No description provided for @onboardingGoalQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Qu’aimerais-tu améliorer ?'**
  String get onboardingGoalQuestion;

  /// No description provided for @onboardingGoalHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ce que tu veux travailler en premier.'**
  String get onboardingGoalHint;

  /// No description provided for @onboardingLevelQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Tu pars d’où ?'**
  String get onboardingLevelQuestion;

  /// No description provided for @onboardingLevelHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisis le niveau qui décrit le mieux ton expérience.'**
  String get onboardingLevelHint;

  /// No description provided for @onboardingBeginnerHint.
  ///
  /// In fr, this message translates to:
  /// **'Je veux apprendre les bases.'**
  String get onboardingBeginnerHint;

  /// No description provided for @onboardingIntermediateHint.
  ///
  /// In fr, this message translates to:
  /// **'J’ai déjà pratiqué et je veux progresser.'**
  String get onboardingIntermediateHint;

  /// No description provided for @onboardingPaceQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Quel rythme te convient ?'**
  String get onboardingPaceQuestion;

  /// No description provided for @onboardingPaceHint.
  ///
  /// In fr, this message translates to:
  /// **'Combien de temps peux-tu consacrer à la pratique chaque jour ?'**
  String get onboardingPaceHint;

  /// No description provided for @onboardingFiveMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Pour commencer en douceur.'**
  String get onboardingFiveMinutes;

  /// No description provided for @onboardingTenMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Pour pratiquer un peu plus.'**
  String get onboardingTenMinutes;

  /// No description provided for @onboardingFifteenMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Pour prendre le temps d’approfondir.'**
  String get onboardingFifteenMinutes;

  /// No description provided for @onboardingBack.
  ///
  /// In fr, this message translates to:
  /// **'Étape précédente'**
  String get onboardingBack;

  /// No description provided for @onboardingLight.
  ///
  /// In fr, this message translates to:
  /// **'Activer le thème clair'**
  String get onboardingLight;

  /// No description provided for @onboardingDark.
  ///
  /// In fr, this message translates to:
  /// **'Activer le thème sombre'**
  String get onboardingDark;

  /// No description provided for @onboardingContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get onboardingContinue;

  /// No description provided for @onboardingReview.
  ///
  /// In fr, this message translates to:
  /// **'Voir mon plan'**
  String get onboardingReview;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer mon entraînement'**
  String get onboardingStart;

  /// No description provided for @onboardingGuestNote.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte requis.'**
  String get onboardingGuestNote;

  /// No description provided for @onboardingReady.
  ///
  /// In fr, this message translates to:
  /// **'Ton plan est prêt !'**
  String get onboardingReady;

  /// No description provided for @onboardingReadyHint.
  ///
  /// In fr, this message translates to:
  /// **'Voici tes choix pour commencer.'**
  String get onboardingReadyHint;

  /// No description provided for @onboardingPerDay.
  ///
  /// In fr, this message translates to:
  /// **'Chaque jour'**
  String get onboardingPerDay;

  /// No description provided for @onboardingStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step} sur {total}'**
  String onboardingStep(int step, int total);

  /// No description provided for @onboardingGoalGeneralHint.
  ///
  /// In fr, this message translates to:
  /// **'Trouver tes mots avec fluidité au quotidien.'**
  String get onboardingGoalGeneralHint;

  /// No description provided for @onboardingGoalConfidenceHint.
  ///
  /// In fr, this message translates to:
  /// **'Apprivoiser le trac et poser ta présence.'**
  String get onboardingGoalConfidenceHint;

  /// No description provided for @onboardingGoalDictionHint.
  ///
  /// In fr, this message translates to:
  /// **'Articuler nettement et maîtriser ton débit.'**
  String get onboardingGoalDictionHint;

  /// No description provided for @onboardingGoalSpeechHint.
  ///
  /// In fr, this message translates to:
  /// **'Répéter un oral, un pitch ou un exposé.'**
  String get onboardingGoalSpeechHint;

  /// No description provided for @onboardingEloGoalGeneral.
  ///
  /// In fr, this message translates to:
  /// **'Super choix ! On va fluidifier ton expression pas à pas.'**
  String get onboardingEloGoalGeneral;

  /// No description provided for @onboardingEloGoalConfidence.
  ///
  /// In fr, this message translates to:
  /// **'On apprivoise le trac ensemble, sans jamais te juger.'**
  String get onboardingEloGoalConfidence;

  /// No description provided for @onboardingEloGoalDiction.
  ///
  /// In fr, this message translates to:
  /// **'Chouette ! Virelangues et exercices vocaux t’attendent.'**
  String get onboardingEloGoalDiction;

  /// No description provided for @onboardingEloGoalSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Top ! Le prompteur va t’aider à arriver prêt le jour J.'**
  String get onboardingEloGoalSpeech;

  /// No description provided for @onboardingEloLevelBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Parfait pour démarrer : des exercices courts et guidés.'**
  String get onboardingEloLevelBeginner;

  /// No description provided for @onboardingEloLevelIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'Super base ! On va affiner ton rythme et ton impact.'**
  String get onboardingEloLevelIntermediate;

  /// No description provided for @onboardingEloPace.
  ///
  /// In fr, this message translates to:
  /// **'La régularité compte plus que la durée. Modifiable à tout moment.'**
  String get onboardingEloPace;

  /// No description provided for @onboardingEloReady.
  ///
  /// In fr, this message translates to:
  /// **'Bravo ! Tout est calé pour ta première séance.'**
  String get onboardingEloReady;

  /// No description provided for @onboardingRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Conseillé'**
  String get onboardingRecommended;

  /// No description provided for @onboardingPaceExpress.
  ///
  /// In fr, this message translates to:
  /// **'Express'**
  String get onboardingPaceExpress;

  /// No description provided for @onboardingPaceRegular.
  ///
  /// In fr, this message translates to:
  /// **'Régulier'**
  String get onboardingPaceRegular;

  /// No description provided for @onboardingPaceIntensive.
  ///
  /// In fr, this message translates to:
  /// **'Intensif'**
  String get onboardingPaceIntensive;

  /// No description provided for @onboardingWeeklyMinutes.
  ///
  /// In fr, this message translates to:
  /// **'~{minutes} min / sem.'**
  String onboardingWeeklyMinutes(int minutes);

  /// No description provided for @onboardingFirstSessionTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ta première séance'**
  String get onboardingFirstSessionTitle;

  /// No description provided for @onboardingFirstSessionGeneral.
  ///
  /// In fr, this message translates to:
  /// **'Respiration calme + lecture fluide au prompteur ({minutes} min).'**
  String onboardingFirstSessionGeneral(int minutes);

  /// No description provided for @onboardingFirstSessionConfidence.
  ///
  /// In fr, this message translates to:
  /// **'Ancrage du souffle + prise de parole posée ({minutes} min).'**
  String onboardingFirstSessionConfidence(int minutes);

  /// No description provided for @onboardingFirstSessionDiction.
  ///
  /// In fr, this message translates to:
  /// **'Échauffement articulation + virelangues ciblés ({minutes} min).'**
  String onboardingFirstSessionDiction(int minutes);

  /// No description provided for @onboardingFirstSessionSpeech.
  ///
  /// In fr, this message translates to:
  /// **'Découverte des repères + répétition guidée ({minutes} min).'**
  String onboardingFirstSessionSpeech(int minutes);

  /// No description provided for @onboardingEditChoice.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get onboardingEditChoice;

  /// No description provided for @profileGuestModeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode invité hors ligne'**
  String get profileGuestModeTitle;

  /// No description provided for @profileGuestModeBody.
  ///
  /// In fr, this message translates to:
  /// **'Tout fonctionne sur ton téléphone. Le compte et la synchronisation facultatifs arrivent bientôt.'**
  String get profileGuestModeBody;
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
