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

  @override
  String get navSpeeches => 'Discours';

  @override
  String get navDiction => 'Diction';

  @override
  String get navMe => 'Moi';

  @override
  String get speechesHeadlineStart => 'Ta voix, ton ';

  @override
  String get speechesHeadlineWord => 'rythme';

  @override
  String get speechesHeadlineEnd => '.';

  @override
  String get speechesReadNow => 'À lire maintenant';

  @override
  String get speechesReadNowButton => 'Lire maintenant';

  @override
  String get speechesOratorsTitle => 'Grands orateurs';

  @override
  String get speechesSeeAll => 'Tout voir';

  @override
  String get speechesAllOrators => 'Tous les orateurs';

  @override
  String speechesVoices(int count) {
    return '$count voix';
  }

  @override
  String get speechesExploreTitle => 'Explorer';

  @override
  String speechesCount(int count) {
    return '$count discours';
  }

  @override
  String get speechesFooter => 'Textes du domaine public · hors ligne';

  @override
  String get speechesEmptyTitle => 'Aucun discours ici';

  @override
  String get speechesEmptyBody => 'Change de niveau ou retire un filtre.';

  @override
  String get speechesEmptyAction => 'Retirer les filtres';

  @override
  String get speechesLoadError => 'Le contenu n\'a pas pu être chargé.';

  @override
  String get speechesRetry => 'Réessayer';

  @override
  String get speechesNotFound => 'Contenu introuvable';

  @override
  String get levelHintBeginner => 'Textes courts, phrases simples';

  @override
  String get levelHintIntermediate => 'Phrases plus longues, pauses marquées';

  @override
  String get levelHintAdvanced => 'Périodes amples, contrastes';

  @override
  String get levelHintExpert => 'Langue classique, grand souffle';

  @override
  String levelProgress(int read, int total) {
    return '$read sur $total lus';
  }

  @override
  String get languageFr => 'FR';

  @override
  String get languageVo => 'VO';

  @override
  String get languageAll => 'Tout';

  @override
  String get languageLabel => 'Langue';

  @override
  String get filtersButton => 'Filtres';

  @override
  String get filtersClearAll => 'Tout effacer';

  @override
  String filtersRemove(String name) {
    return 'Retirer le filtre $name';
  }

  @override
  String get filtersTitle => 'Filtrer les discours';

  @override
  String get filtersTheme => 'Thème';

  @override
  String get filtersEra => 'Époque';

  @override
  String get filtersRegion => 'Région';

  @override
  String get filtersRole => 'Type d\'orateur';

  @override
  String get filtersReset => 'Réinitialiser';

  @override
  String filtersShow(int count) {
    return 'Voir $count discours';
  }

  @override
  String get filtersClose => 'Fermer';

  @override
  String get eraBefore1789 => 'Avant 1789';

  @override
  String get eraRevolution => 'Révolution';

  @override
  String get eraNineteenth => 'XIXe siècle';

  @override
  String get eraEarlyTwentieth => '1900–1945';

  @override
  String get eraAfter1945 => 'Après 1945';

  @override
  String get oratorsKicker => 'Grands orateurs';

  @override
  String get oratorsHeadlineStart => 'Les ';

  @override
  String get oratorsHeadlineWord => 'voix';

  @override
  String get oratorsHeadlineEnd => ' qui ont marqué l\'histoire.';

  @override
  String oratorsSummary(int orators, int speeches) {
    return '$orators orateurs · $speeches discours du domaine public';
  }

  @override
  String get oratorsSearchHint => 'Rechercher un orateur, un pays…';

  @override
  String get oratorsRegionAll => 'Toutes';

  @override
  String oratorsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orateurs',
      one: '1 orateur',
      zero: 'Aucun orateur',
    );
    return '$_temp0';
  }

  @override
  String get oratorsSortEra => 'Époque';

  @override
  String get oratorsSortAz => 'A–Z';

  @override
  String get oratorsSortLabel => 'Tri';

  @override
  String get oratorsGenBefore1700 => 'Nés avant 1700';

  @override
  String get oratorsGen18 => 'Nés au XVIIIe siècle';

  @override
  String get oratorsGenEarly19 => 'Nés de 1800 à 1849';

  @override
  String get oratorsGenLate19 => 'Nés de 1850 à 1899';

  @override
  String get oratorsGen20 => 'Nés au XXe siècle';

  @override
  String get oratorsEmptyTitle => 'Aucun orateur trouvé';

  @override
  String get oratorsEmptyBody => 'Essaie un autre nom ou un pays.';

  @override
  String get oratorSpeechesTitle => 'Ses discours';

  @override
  String get speechVoBadge => 'VO';

  @override
  String get speechVoLong => 'VO anglaise';

  @override
  String speechMinutes(int count) {
    return '~$count min';
  }

  @override
  String speechSeconds(int count) {
    return '~$count s';
  }

  @override
  String speechWords(int count) {
    return '$count mots';
  }

  @override
  String get speechRead => 'Lire';

  @override
  String get speechDone => 'Lu';

  @override
  String get speechExcerpt => 'Extrait';

  @override
  String get speechFullText => 'Texte intégral';

  @override
  String speechLicense(String license) {
    return 'Licence : $license';
  }

  @override
  String speechSource(String source) {
    return 'Source : $source';
  }

  @override
  String get speechFavoriteAdd => 'Ajouter aux favoris';

  @override
  String get speechFavoriteRemove => 'Retirer des favoris';

  @override
  String speechTone(String note) {
    return 'Ton : $note';
  }

  @override
  String get markerPause => 'Pause';

  @override
  String get markerSilence => 'Silence';

  @override
  String get markerBreath => 'Respire';

  @override
  String get navBack => 'Retour';

  @override
  String get dictionKicker => 'Diction';

  @override
  String get dictionHeadlineStart => 'Chaque ';

  @override
  String get dictionHeadlineWord => 'syllabe';

  @override
  String get dictionHeadlineEnd => ' compte.';

  @override
  String dictionProgress(int done, int total) {
    return '$done / $total phrases travaillées';
  }

  @override
  String get dictionHintBeginner => 'Un son travaillé, phrase courte';

  @override
  String get dictionHintIntermediate => 'Deux sons qui alternent';

  @override
  String get dictionHintAdvanced => 'Enchaînements rapides';

  @override
  String get dictionHintExpert => 'Phrases longues et pièges sonores';

  @override
  String dictionSound(String focus) {
    return 'Son $focus';
  }

  @override
  String get dictionWorked => 'Travaillée';

  @override
  String dictionPosition(String level, int index, int total) {
    return '$level · $index / $total';
  }

  @override
  String get dictionSpeedLabel => 'Vitesse';

  @override
  String get dictionSpeedSlow => 'Lent';

  @override
  String get dictionSpeedNormal => 'Normal';

  @override
  String get dictionSpeedFast => 'Rapide';

  @override
  String get dictionStart => 'Lancer le rythme';

  @override
  String get dictionStop => 'Arrêter';

  @override
  String get dictionPrevious => 'Précédente';

  @override
  String get dictionNext => 'Suivante';

  @override
  String get dictionFinish => 'Terminer';

  @override
  String get meKicker => 'Moi';

  @override
  String get meHeadlineStart => 'Ta voix ';

  @override
  String get meHeadlineWord => 'progresse';

  @override
  String get meHeadlineEnd => '.';

  @override
  String meReaderLevel(String level) {
    return 'Lecteur $level';
  }

  @override
  String meMinutes(int count) {
    return 'environ $count min à voix haute';
  }

  @override
  String get meFirstSpeech => 'ton premier discours t\'attend';

  @override
  String get meStatSpeeches => 'Discours lus';

  @override
  String get meStatTwisters => 'Phrases travaillées';

  @override
  String meStatOutOf(int total) {
    return 'sur $total';
  }

  @override
  String get meTabFavorites => 'Favoris';

  @override
  String get meTabRead => 'Lus';

  @override
  String get meLibraryLabel => 'Ma bibliothèque';

  @override
  String get meFavoritesEmptyTitle => 'Pas encore de favori';

  @override
  String get meFavoritesEmptyBody =>
      'Touche le cœur d\'un discours pour le garder sous la main.';

  @override
  String get meReadEmptyTitle => 'Rien de lu pour l\'instant';

  @override
  String get meReadEmptyBody =>
      'Lis un discours jusqu\'au bout pour le retrouver ici.';

  @override
  String get meTeleprompterTitle => 'Mon prompteur';

  @override
  String get meTeleprompterPreview => 'Aperçu en direct';

  @override
  String get meTextSize => 'Taille du texte';

  @override
  String get meTextSizeNormal => 'Normale';

  @override
  String get meTextSizeLarge => 'Grande';

  @override
  String get meTextSizeXLarge => 'Très grande';

  @override
  String get meMarks => 'Marques de lecture';

  @override
  String get meMarksBody => 'Pauses, souffles et mots forts';

  @override
  String get meLevelTitle => 'Mon niveau';

  @override
  String get meLevelNote => '1er niveau proposé';

  @override
  String get meAppearanceTitle => 'Apparence';

  @override
  String get meThemeLight => 'Clair';

  @override
  String get meThemeDark => 'Sombre';

  @override
  String get mePrivacyTitle => 'Tout reste sur ton téléphone';

  @override
  String get mePrivacyBody => 'Pas de compte, pas de publicité.';

  @override
  String get meWipe => 'Effacer mes données';

  @override
  String get meWipeTitle => 'Effacer tes données ?';

  @override
  String get meWipeBody =>
      'Tes discours lus, tes phrases travaillées, tes favoris et tes réglages seront effacés. C\'est définitif.';

  @override
  String get meWipeConfirm => 'Effacer';

  @override
  String get meWipeCancel => 'Annuler';

  @override
  String get meWipeDone => 'Données effacées';

  @override
  String get meFooter => 'Elokent · version MVP';
}
