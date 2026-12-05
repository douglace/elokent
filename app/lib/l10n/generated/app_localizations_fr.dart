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
  String get appTagline => 'L\'éloquence se cultive une voix à la fois.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navSpeeches => 'Discours';

  @override
  String get navExercises => 'S\'entraîner';

  @override
  String get navCulture => 'Culture';

  @override
  String get navProfile => 'Profil';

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
  String get homeDailyRoutineSubtitle =>
      '1 échauffement · 1 citation · 1 discours';

  @override
  String get homeQuoteOfTheDay => 'Citation du jour';

  @override
  String get homeStartDemoTeleprompter => 'Tester le téléprompteur';

  @override
  String get speechesTitle => 'Bibliothèque de discours';

  @override
  String get speechesMySpeeches => 'Mes discours';

  @override
  String get exercisesTitle => 'S\'entraîner';

  @override
  String get exercisesTongueTwisters => 'Virelangues & Diction';

  @override
  String get exercisesBreathing => 'Respiration & Souffle';

  @override
  String get exercisesImprovisation => 'Improvisation chronométrée';

  @override
  String get cultureTitle => 'Citations & Astuces';

  @override
  String get cultureQuotes => 'Citations';

  @override
  String get cultureTips => 'Astuces d\'éloquence';

  @override
  String get profileTitle => 'Profil & Progrès';

  @override
  String get teleprompterPlay => 'Lecture';

  @override
  String get teleprompterPause => 'Pause';

  @override
  String get teleprompterReset => 'Recommencer';

  @override
  String get teleprompterMarkers => 'Balises';

  @override
  String teleprompterWpmLabel(int wpm) {
    return '$wpm MPM';
  }
}
