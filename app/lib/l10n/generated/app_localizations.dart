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

  /// No description provided for @navSpeeches.
  ///
  /// In fr, this message translates to:
  /// **'Discours'**
  String get navSpeeches;

  /// No description provided for @navDiction.
  ///
  /// In fr, this message translates to:
  /// **'Diction'**
  String get navDiction;

  /// No description provided for @navMe.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get navMe;

  /// No description provided for @speechesHeadlineStart.
  ///
  /// In fr, this message translates to:
  /// **'Ta voix, ton '**
  String get speechesHeadlineStart;

  /// No description provided for @speechesHeadlineWord.
  ///
  /// In fr, this message translates to:
  /// **'rythme'**
  String get speechesHeadlineWord;

  /// No description provided for @speechesHeadlineEnd.
  ///
  /// In fr, this message translates to:
  /// **'.'**
  String get speechesHeadlineEnd;

  /// No description provided for @speechesReadNow.
  ///
  /// In fr, this message translates to:
  /// **'À lire maintenant'**
  String get speechesReadNow;

  /// No description provided for @speechesReadNowButton.
  ///
  /// In fr, this message translates to:
  /// **'Lire maintenant'**
  String get speechesReadNowButton;

  /// No description provided for @speechesOratorsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Grands orateurs'**
  String get speechesOratorsTitle;

  /// No description provided for @speechesSeeAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout voir'**
  String get speechesSeeAll;

  /// No description provided for @speechesAllOrators.
  ///
  /// In fr, this message translates to:
  /// **'Tous les orateurs'**
  String get speechesAllOrators;

  /// No description provided for @speechesVoices.
  ///
  /// In fr, this message translates to:
  /// **'{count} voix'**
  String speechesVoices(int count);

  /// No description provided for @speechesExploreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get speechesExploreTitle;

  /// No description provided for @speechesCount.
  ///
  /// In fr, this message translates to:
  /// **'{count} discours'**
  String speechesCount(int count);

  /// No description provided for @speechesFooter.
  ///
  /// In fr, this message translates to:
  /// **'Textes du domaine public · hors ligne'**
  String get speechesFooter;

  /// No description provided for @speechesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun discours ici'**
  String get speechesEmptyTitle;

  /// No description provided for @speechesEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Change de niveau ou retire un filtre.'**
  String get speechesEmptyBody;

  /// No description provided for @speechesEmptyAction.
  ///
  /// In fr, this message translates to:
  /// **'Retirer les filtres'**
  String get speechesEmptyAction;

  /// No description provided for @speechesLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Le contenu n\'a pas pu être chargé.'**
  String get speechesLoadError;

  /// No description provided for @speechesRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get speechesRetry;

  /// No description provided for @speechesNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Contenu introuvable'**
  String get speechesNotFound;

  /// No description provided for @levelHintBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Textes courts, phrases simples'**
  String get levelHintBeginner;

  /// No description provided for @levelHintIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'Phrases plus longues, pauses marquées'**
  String get levelHintIntermediate;

  /// No description provided for @levelHintAdvanced.
  ///
  /// In fr, this message translates to:
  /// **'Périodes amples, contrastes'**
  String get levelHintAdvanced;

  /// No description provided for @levelHintExpert.
  ///
  /// In fr, this message translates to:
  /// **'Langue classique, grand souffle'**
  String get levelHintExpert;

  /// No description provided for @levelProgress.
  ///
  /// In fr, this message translates to:
  /// **'{read} sur {total} lus'**
  String levelProgress(int read, int total);

  /// No description provided for @languageFr.
  ///
  /// In fr, this message translates to:
  /// **'FR'**
  String get languageFr;

  /// No description provided for @languageVo.
  ///
  /// In fr, this message translates to:
  /// **'VO'**
  String get languageVo;

  /// No description provided for @languageAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get languageAll;

  /// No description provided for @languageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get languageLabel;

  /// No description provided for @filtersButton.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get filtersButton;

  /// No description provided for @filtersClearAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get filtersClearAll;

  /// No description provided for @filtersRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le filtre {name}'**
  String filtersRemove(String name);

  /// No description provided for @filtersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Filtrer les discours'**
  String get filtersTitle;

  /// No description provided for @filtersTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get filtersTheme;

  /// No description provided for @filtersEra.
  ///
  /// In fr, this message translates to:
  /// **'Époque'**
  String get filtersEra;

  /// No description provided for @filtersRegion.
  ///
  /// In fr, this message translates to:
  /// **'Région'**
  String get filtersRegion;

  /// No description provided for @filtersRole.
  ///
  /// In fr, this message translates to:
  /// **'Type d\'orateur'**
  String get filtersRole;

  /// No description provided for @filtersReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get filtersReset;

  /// No description provided for @filtersShow.
  ///
  /// In fr, this message translates to:
  /// **'Voir {count} discours'**
  String filtersShow(int count);

  /// No description provided for @filtersClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get filtersClose;

  /// No description provided for @eraBefore1789.
  ///
  /// In fr, this message translates to:
  /// **'Avant 1789'**
  String get eraBefore1789;

  /// No description provided for @eraRevolution.
  ///
  /// In fr, this message translates to:
  /// **'Révolution'**
  String get eraRevolution;

  /// No description provided for @eraNineteenth.
  ///
  /// In fr, this message translates to:
  /// **'XIXe siècle'**
  String get eraNineteenth;

  /// No description provided for @eraEarlyTwentieth.
  ///
  /// In fr, this message translates to:
  /// **'1900–1945'**
  String get eraEarlyTwentieth;

  /// No description provided for @eraAfter1945.
  ///
  /// In fr, this message translates to:
  /// **'Après 1945'**
  String get eraAfter1945;

  /// No description provided for @oratorsKicker.
  ///
  /// In fr, this message translates to:
  /// **'Grands orateurs'**
  String get oratorsKicker;

  /// No description provided for @oratorsHeadlineStart.
  ///
  /// In fr, this message translates to:
  /// **'Les '**
  String get oratorsHeadlineStart;

  /// No description provided for @oratorsHeadlineWord.
  ///
  /// In fr, this message translates to:
  /// **'voix'**
  String get oratorsHeadlineWord;

  /// No description provided for @oratorsHeadlineEnd.
  ///
  /// In fr, this message translates to:
  /// **' qui ont marqué l\'histoire.'**
  String get oratorsHeadlineEnd;

  /// No description provided for @oratorsSummary.
  ///
  /// In fr, this message translates to:
  /// **'{orators} orateurs · {speeches} discours du domaine public'**
  String oratorsSummary(int orators, int speeches);

  /// No description provided for @oratorsSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un orateur, un pays…'**
  String get oratorsSearchHint;

  /// No description provided for @oratorsRegionAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get oratorsRegionAll;

  /// No description provided for @oratorsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun orateur} =1{1 orateur} other{{count} orateurs}}'**
  String oratorsCount(int count);

  /// No description provided for @oratorsSortEra.
  ///
  /// In fr, this message translates to:
  /// **'Époque'**
  String get oratorsSortEra;

  /// No description provided for @oratorsSortAz.
  ///
  /// In fr, this message translates to:
  /// **'A–Z'**
  String get oratorsSortAz;

  /// No description provided for @oratorsSortLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tri'**
  String get oratorsSortLabel;

  /// No description provided for @oratorsGenBefore1700.
  ///
  /// In fr, this message translates to:
  /// **'Nés avant 1700'**
  String get oratorsGenBefore1700;

  /// No description provided for @oratorsGen18.
  ///
  /// In fr, this message translates to:
  /// **'Nés au XVIIIe siècle'**
  String get oratorsGen18;

  /// No description provided for @oratorsGenEarly19.
  ///
  /// In fr, this message translates to:
  /// **'Nés de 1800 à 1849'**
  String get oratorsGenEarly19;

  /// No description provided for @oratorsGenLate19.
  ///
  /// In fr, this message translates to:
  /// **'Nés de 1850 à 1899'**
  String get oratorsGenLate19;

  /// No description provided for @oratorsGen20.
  ///
  /// In fr, this message translates to:
  /// **'Nés au XXe siècle'**
  String get oratorsGen20;

  /// No description provided for @oratorsEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun orateur trouvé'**
  String get oratorsEmptyTitle;

  /// No description provided for @oratorsEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Essaie un autre nom ou un pays.'**
  String get oratorsEmptyBody;

  /// No description provided for @oratorSpeechesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ses discours'**
  String get oratorSpeechesTitle;

  /// No description provided for @speechVoBadge.
  ///
  /// In fr, this message translates to:
  /// **'VO'**
  String get speechVoBadge;

  /// No description provided for @speechVoLong.
  ///
  /// In fr, this message translates to:
  /// **'VO anglaise'**
  String get speechVoLong;

  /// No description provided for @speechMinutes.
  ///
  /// In fr, this message translates to:
  /// **'~{count} min'**
  String speechMinutes(int count);

  /// No description provided for @speechSeconds.
  ///
  /// In fr, this message translates to:
  /// **'~{count} s'**
  String speechSeconds(int count);

  /// No description provided for @speechWords.
  ///
  /// In fr, this message translates to:
  /// **'{count} mots'**
  String speechWords(int count);

  /// No description provided for @speechRead.
  ///
  /// In fr, this message translates to:
  /// **'Lire'**
  String get speechRead;

  /// No description provided for @speechDone.
  ///
  /// In fr, this message translates to:
  /// **'Lu'**
  String get speechDone;

  /// No description provided for @speechExcerpt.
  ///
  /// In fr, this message translates to:
  /// **'Extrait'**
  String get speechExcerpt;

  /// No description provided for @speechFullText.
  ///
  /// In fr, this message translates to:
  /// **'Texte intégral'**
  String get speechFullText;

  /// No description provided for @speechLicense.
  ///
  /// In fr, this message translates to:
  /// **'Licence : {license}'**
  String speechLicense(String license);

  /// No description provided for @speechSource.
  ///
  /// In fr, this message translates to:
  /// **'Source : {source}'**
  String speechSource(String source);

  /// No description provided for @speechFavoriteAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get speechFavoriteAdd;

  /// No description provided for @speechFavoriteRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get speechFavoriteRemove;

  /// No description provided for @speechTone.
  ///
  /// In fr, this message translates to:
  /// **'Ton : {note}'**
  String speechTone(String note);

  /// No description provided for @markerPause.
  ///
  /// In fr, this message translates to:
  /// **'Pause'**
  String get markerPause;

  /// No description provided for @markerSilence.
  ///
  /// In fr, this message translates to:
  /// **'Silence'**
  String get markerSilence;

  /// No description provided for @markerBreath.
  ///
  /// In fr, this message translates to:
  /// **'Respire'**
  String get markerBreath;

  /// No description provided for @navBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get navBack;

  /// No description provided for @dictionKicker.
  ///
  /// In fr, this message translates to:
  /// **'Diction'**
  String get dictionKicker;

  /// No description provided for @dictionHeadlineStart.
  ///
  /// In fr, this message translates to:
  /// **'Chaque '**
  String get dictionHeadlineStart;

  /// No description provided for @dictionHeadlineWord.
  ///
  /// In fr, this message translates to:
  /// **'syllabe'**
  String get dictionHeadlineWord;

  /// No description provided for @dictionHeadlineEnd.
  ///
  /// In fr, this message translates to:
  /// **' compte.'**
  String get dictionHeadlineEnd;

  /// No description provided for @dictionProgress.
  ///
  /// In fr, this message translates to:
  /// **'{done} / {total} phrases travaillées'**
  String dictionProgress(int done, int total);

  /// No description provided for @dictionHintBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Un son travaillé, phrase courte'**
  String get dictionHintBeginner;

  /// No description provided for @dictionHintIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'Deux sons qui alternent'**
  String get dictionHintIntermediate;

  /// No description provided for @dictionHintAdvanced.
  ///
  /// In fr, this message translates to:
  /// **'Enchaînements rapides'**
  String get dictionHintAdvanced;

  /// No description provided for @dictionHintExpert.
  ///
  /// In fr, this message translates to:
  /// **'Phrases longues et pièges sonores'**
  String get dictionHintExpert;

  /// No description provided for @dictionSound.
  ///
  /// In fr, this message translates to:
  /// **'Son {focus}'**
  String dictionSound(String focus);

  /// No description provided for @dictionWorked.
  ///
  /// In fr, this message translates to:
  /// **'Travaillée'**
  String get dictionWorked;

  /// No description provided for @dictionPosition.
  ///
  /// In fr, this message translates to:
  /// **'{level} · {index} / {total}'**
  String dictionPosition(String level, int index, int total);

  /// No description provided for @dictionSpeedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse'**
  String get dictionSpeedLabel;

  /// No description provided for @dictionSpeedSlow.
  ///
  /// In fr, this message translates to:
  /// **'Lent'**
  String get dictionSpeedSlow;

  /// No description provided for @dictionSpeedNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normal'**
  String get dictionSpeedNormal;

  /// No description provided for @dictionSpeedFast.
  ///
  /// In fr, this message translates to:
  /// **'Rapide'**
  String get dictionSpeedFast;

  /// No description provided for @dictionStart.
  ///
  /// In fr, this message translates to:
  /// **'Lancer le rythme'**
  String get dictionStart;

  /// No description provided for @dictionStop.
  ///
  /// In fr, this message translates to:
  /// **'Arrêter'**
  String get dictionStop;

  /// No description provided for @dictionPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Précédente'**
  String get dictionPrevious;

  /// No description provided for @dictionNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivante'**
  String get dictionNext;

  /// No description provided for @dictionFinish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get dictionFinish;

  /// No description provided for @meKicker.
  ///
  /// In fr, this message translates to:
  /// **'Moi'**
  String get meKicker;

  /// No description provided for @meHeadlineStart.
  ///
  /// In fr, this message translates to:
  /// **'Ta voix '**
  String get meHeadlineStart;

  /// No description provided for @meHeadlineWord.
  ///
  /// In fr, this message translates to:
  /// **'progresse'**
  String get meHeadlineWord;

  /// No description provided for @meHeadlineEnd.
  ///
  /// In fr, this message translates to:
  /// **'.'**
  String get meHeadlineEnd;

  /// No description provided for @meReaderLevel.
  ///
  /// In fr, this message translates to:
  /// **'Lecteur {level}'**
  String meReaderLevel(String level);

  /// No description provided for @meMinutes.
  ///
  /// In fr, this message translates to:
  /// **'environ {count} min à voix haute'**
  String meMinutes(int count);

  /// No description provided for @meFirstSpeech.
  ///
  /// In fr, this message translates to:
  /// **'ton premier discours t\'attend'**
  String get meFirstSpeech;

  /// No description provided for @meStatSpeeches.
  ///
  /// In fr, this message translates to:
  /// **'Discours lus'**
  String get meStatSpeeches;

  /// No description provided for @meStatTwisters.
  ///
  /// In fr, this message translates to:
  /// **'Phrases travaillées'**
  String get meStatTwisters;

  /// No description provided for @meStatOutOf.
  ///
  /// In fr, this message translates to:
  /// **'sur {total}'**
  String meStatOutOf(int total);

  /// No description provided for @meTabFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get meTabFavorites;

  /// No description provided for @meTabRead.
  ///
  /// In fr, this message translates to:
  /// **'Lus'**
  String get meTabRead;

  /// No description provided for @meLibraryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ma bibliothèque'**
  String get meLibraryLabel;

  /// No description provided for @meFavoritesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de favori'**
  String get meFavoritesEmptyTitle;

  /// No description provided for @meFavoritesEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Touche le cœur d\'un discours pour le garder sous la main.'**
  String get meFavoritesEmptyBody;

  /// No description provided for @meReadEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien de lu pour l\'instant'**
  String get meReadEmptyTitle;

  /// No description provided for @meReadEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Lis un discours jusqu\'au bout pour le retrouver ici.'**
  String get meReadEmptyBody;

  /// No description provided for @meTeleprompterTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon prompteur'**
  String get meTeleprompterTitle;

  /// No description provided for @meTeleprompterPreview.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu en direct'**
  String get meTeleprompterPreview;

  /// No description provided for @meTextSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get meTextSize;

  /// No description provided for @meTextSizeNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normale'**
  String get meTextSizeNormal;

  /// No description provided for @meTextSizeLarge.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get meTextSizeLarge;

  /// No description provided for @meTextSizeXLarge.
  ///
  /// In fr, this message translates to:
  /// **'Très grande'**
  String get meTextSizeXLarge;

  /// No description provided for @meMarks.
  ///
  /// In fr, this message translates to:
  /// **'Marques de lecture'**
  String get meMarks;

  /// No description provided for @meMarksBody.
  ///
  /// In fr, this message translates to:
  /// **'Pauses, souffles et mots forts'**
  String get meMarksBody;

  /// No description provided for @meLevelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon niveau'**
  String get meLevelTitle;

  /// No description provided for @meLevelNote.
  ///
  /// In fr, this message translates to:
  /// **'1er niveau proposé'**
  String get meLevelNote;

  /// No description provided for @meAppearanceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get meAppearanceTitle;

  /// No description provided for @meThemeLight.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get meThemeLight;

  /// No description provided for @meThemeDark.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get meThemeDark;

  /// No description provided for @mePrivacyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout reste sur ton téléphone'**
  String get mePrivacyTitle;

  /// No description provided for @mePrivacyBody.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte, pas de publicité.'**
  String get mePrivacyBody;

  /// No description provided for @meWipe.
  ///
  /// In fr, this message translates to:
  /// **'Effacer mes données'**
  String get meWipe;

  /// No description provided for @meWipeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Effacer tes données ?'**
  String get meWipeTitle;

  /// No description provided for @meWipeBody.
  ///
  /// In fr, this message translates to:
  /// **'Tes discours lus, tes phrases travaillées, tes favoris et tes réglages seront effacés. C\'est définitif.'**
  String get meWipeBody;

  /// No description provided for @meWipeConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get meWipeConfirm;

  /// No description provided for @meWipeCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get meWipeCancel;

  /// No description provided for @meWipeDone.
  ///
  /// In fr, this message translates to:
  /// **'Données effacées'**
  String get meWipeDone;

  /// No description provided for @meFooter.
  ///
  /// In fr, this message translates to:
  /// **'Elokent · version MVP'**
  String get meFooter;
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
