// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Elokent';

  @override
  String get appTagline => 'Parle. Ose. Progresse.';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navAcademy => 'Académie';

  @override
  String get navStudio => 'Studio';

  @override
  String get navTraining => 'Entraînement';

  @override
  String get navProgress => 'Progression';

  @override
  String get levelBeginner => 'Débutant';

  @override
  String get levelIntermediate => 'Intermédiaire';

  @override
  String get levelAdvanced => 'Avancé';

  @override
  String get levelExpert => 'Expert';

  @override
  String get homeDailyRoutineTitle => 'Routine 5 minutes';

  @override
  String homeDailyRoutineSubtitle(int minutes) {
    return 'Ton objectif quotidien : $minutes min de pratique orale.';
  }

  @override
  String get homeQuoteOfTheDay => 'Citation du jour';

  @override
  String get homeStartSession => 'Commencer ma séance';

  @override
  String get academyTitle => 'Académie';

  @override
  String get academySpeechesTab => 'Discours';

  @override
  String get academyCultureTab => 'Citations & Astuces';

  @override
  String get studioTitle => 'Studio';

  @override
  String get studioSubtitle =>
      'Rédige, importe et répète tes propres discours au téléprompteur.';

  @override
  String get studioOpenTeleprompter => 'Ouvrir le téléprompteur';

  @override
  String get trainingTitle => 'Entraînement';

  @override
  String get exercisesTongueTwisters => 'Virelangues & Diction';

  @override
  String get exercisesBreathing => 'Respiration & Souffle';

  @override
  String get exercisesImprovisation => 'Improvisation chronométrée';

  @override
  String get progressTitle => 'Progression';

  @override
  String get teleprompterPlay => 'Lecture';

  @override
  String get teleprompterPause => 'Pause';

  @override
  String get teleprompterReset => 'Recommencer';

  @override
  String get teleprompterMarkers => 'Repères';

  @override
  String teleprompterWpmLabel(int wpm) {
    return '$wpm MPM';
  }

  @override
  String get onboardingGoal => 'Ton objectif';

  @override
  String get onboardingGoalGeneral => 'Mieux m’exprimer';

  @override
  String get onboardingGoalConfidence => 'Gagner en confiance';

  @override
  String get onboardingGoalDiction => 'Améliorer ma diction';

  @override
  String get onboardingGoalSpeech => 'Préparer un discours';

  @override
  String get onboardingLevel => 'Ton niveau';

  @override
  String get onboardingBeginner => 'Débutant';

  @override
  String get onboardingIntermediate => 'Intermédiaire';

  @override
  String get onboardingStorageError =>
      'Impossible d’accéder à tes préférences locales.';

  @override
  String get onboardingSaveError =>
      'Impossible d’enregistrer tes préférences. Réessaie.';

  @override
  String get onboardingRetry => 'Réessayer';

  @override
  String onboardingMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get onboardingStorageInUse =>
      'Elokent est ouvert dans un autre onglet. Ferme cet onglet, puis réessaie.';

  @override
  String get onboardingGoalQuestion => 'Qu’aimerais-tu améliorer ?';

  @override
  String get onboardingGoalHint =>
      'Choisis ce que tu veux travailler en premier.';

  @override
  String get onboardingLevelQuestion => 'Tu pars d’où ?';

  @override
  String get onboardingLevelHint =>
      'Choisis le niveau qui décrit le mieux ton expérience.';

  @override
  String get onboardingBeginnerHint => 'Je veux apprendre les bases.';

  @override
  String get onboardingIntermediateHint =>
      'J’ai déjà pratiqué et je veux progresser.';

  @override
  String get onboardingPaceQuestion => 'Quel rythme te convient ?';

  @override
  String get onboardingPaceHint =>
      'Combien de temps peux-tu consacrer à la pratique chaque jour ?';

  @override
  String get onboardingFiveMinutes => 'Pour commencer en douceur.';

  @override
  String get onboardingTenMinutes => 'Pour pratiquer un peu plus.';

  @override
  String get onboardingFifteenMinutes => 'Pour prendre le temps d’approfondir.';

  @override
  String get onboardingBack => 'Étape précédente';

  @override
  String get onboardingLight => 'Activer le thème clair';

  @override
  String get onboardingDark => 'Activer le thème sombre';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingReview => 'Voir mon plan';

  @override
  String get onboardingStart => 'Commencer mon entraînement';

  @override
  String get onboardingGuestNote => 'Aucun compte requis.';

  @override
  String get onboardingReady => 'Ton plan est prêt !';

  @override
  String get onboardingReadyHint => 'Voici tes choix pour commencer.';

  @override
  String get onboardingPerDay => 'Chaque jour';

  @override
  String onboardingStep(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingGoalGeneralHint =>
      'Trouver tes mots avec fluidité au quotidien.';

  @override
  String get onboardingGoalConfidenceHint =>
      'Apprivoiser le trac et poser ta présence.';

  @override
  String get onboardingGoalDictionHint =>
      'Articuler nettement et maîtriser ton débit.';

  @override
  String get onboardingGoalSpeechHint =>
      'Répéter un oral, un pitch ou un exposé.';

  @override
  String get onboardingEloGoalGeneral =>
      'Super choix ! On va fluidifier ton expression pas à pas.';

  @override
  String get onboardingEloGoalConfidence =>
      'On apprivoise le trac ensemble, sans jamais te juger.';

  @override
  String get onboardingEloGoalDiction =>
      'Chouette ! Virelangues et exercices vocaux t’attendent.';

  @override
  String get onboardingEloGoalSpeech =>
      'Top ! Le prompteur va t’aider à arriver prêt le jour J.';

  @override
  String get onboardingEloLevelBeginner =>
      'Parfait pour démarrer : des exercices courts et guidés.';

  @override
  String get onboardingEloLevelIntermediate =>
      'Super base ! On va affiner ton rythme et ton impact.';

  @override
  String get onboardingEloPace =>
      'La régularité compte plus que la durée. Modifiable à tout moment.';

  @override
  String get onboardingEloReady =>
      'Bravo ! Tout est calé pour ta première séance.';

  @override
  String get onboardingRecommended => 'Conseillé';

  @override
  String get onboardingPaceExpress => 'Express';

  @override
  String get onboardingPaceRegular => 'Régulier';

  @override
  String get onboardingPaceIntensive => 'Intensif';

  @override
  String onboardingWeeklyMinutes(int minutes) {
    return '~$minutes min / sem.';
  }

  @override
  String get onboardingFirstSessionTitle => 'Ta première séance';

  @override
  String onboardingFirstSessionGeneral(int minutes) {
    return 'Respiration calme + lecture fluide au prompteur ($minutes min).';
  }

  @override
  String onboardingFirstSessionConfidence(int minutes) {
    return 'Ancrage du souffle + prise de parole posée ($minutes min).';
  }

  @override
  String onboardingFirstSessionDiction(int minutes) {
    return 'Échauffement articulation + virelangues ciblés ($minutes min).';
  }

  @override
  String onboardingFirstSessionSpeech(int minutes) {
    return 'Découverte des repères + répétition guidée ($minutes min).';
  }

  @override
  String get onboardingEditChoice => 'Modifier';

  @override
  String get profileGuestModeTitle => 'Mode invité hors ligne';

  @override
  String get profileGuestModeBody =>
      'Tout fonctionne sur ton téléphone. Le compte et la synchronisation facultatifs arrivent bientôt.';
}
