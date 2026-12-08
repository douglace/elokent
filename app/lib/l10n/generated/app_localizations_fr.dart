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
  String get onboardingTitle => 'Bienvenue dans Elokent';

  @override
  String get onboardingIntro =>
      'Choisis comment tu veux t’entraîner à prendre la parole.';

  @override
  String get onboardingGoal => 'Ton objectif';

  @override
  String get onboardingGoalGeneral => 'Mieux m’exprimer';

  @override
  String get onboardingGoalConfidence => 'Parler avec confiance';

  @override
  String get onboardingGoalDiction => 'Améliorer ma diction';

  @override
  String get onboardingGoalSpeech => 'Préparer une prise de parole';

  @override
  String get onboardingLevel => 'Ton niveau';

  @override
  String get onboardingBeginner => 'Débutant';

  @override
  String get onboardingIntermediate => 'Intermédiaire';

  @override
  String get onboardingDuration => 'Ton objectif quotidien';

  @override
  String get onboardingGuest => 'Continuer sans compte';

  @override
  String get onboardingLocalNote =>
      'Tes préférences sont enregistrées sur cet appareil.';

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
}
