// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get levelBeginner => 'Débutant';

  @override
  String get levelIntermediate => 'Intermédiaire';

  @override
  String get levelAdvanced => 'Avancé';

  @override
  String get levelExpert => 'Expert';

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
  String get onboardingStorageError =>
      'Impossible d’accéder à tes préférences locales.';

  @override
  String get onboardingSaveError =>
      'Impossible d’enregistrer tes préférences. Réessaie.';

  @override
  String get onboardingRetry => 'Réessayer';

  @override
  String get onboardingStorageInUse =>
      'Elokent est ouvert dans un autre onglet. Ferme cet onglet, puis réessaie.';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingContinue => 'Continuer';

  @override
  String get onboardingStart => 'Commencer';

  @override
  String onboardingStep(int step) {
    return 'Étape $step sur 3';
  }

  @override
  String get navSpeeches => 'Discours';

  @override
  String get navDiction => 'Diction';

  @override
  String get navOrators => 'Orateurs';

  @override
  String get navMe => 'Moi';

  @override
  String get speechesHeadlineStart => 'Ta voix, ton ';

  @override
  String get speechesHeadlineWord => 'rythme';

  @override
  String get speechesHeadlineEnd => '.';

  @override
  String get speechesHeroSubtitle =>
      'Des discours inspirants pour progresser, à ton rythme.';

  @override
  String get speechesTagline => 'Parle. Ose. Progresse.';

  @override
  String get speechesSearchTooltip => 'Rechercher';

  @override
  String get speechesSearchHint => 'Rechercher un discours ou un orateur…';

  @override
  String get speechesSearchEmpty => 'Aucun résultat pour cette recherche.';

  @override
  String get speechesFavoritesTooltip => 'Mes favoris';

  @override
  String get speechesProfileTooltip => 'Mon profil';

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
  String get filtersCategory => 'Catégorie';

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
  String get categoryIa => 'IA';

  @override
  String get categoryClassique => 'Classique';

  @override
  String get categoryPlaidoyer => 'Plaidoyer';

  @override
  String get categoryInspiration => 'Inspiration';

  @override
  String get categoryStorytelling => 'Récit';

  @override
  String get categoryProfessionnel => 'Professionnel';

  @override
  String get categoryEsprit => 'Éloquence';

  @override
  String get speechesQuickAi => 'Discours IA';

  @override
  String get speechAiBadge => 'IA';

  @override
  String get speechAiLong => 'Catégorie IA · Discours complet';

  @override
  String get speechComplete => 'Discours complet';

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
  String get dictionExample => 'Écouter l’exemple';

  @override
  String get dictionVoice => 'Voix d’Élo pendant ma lecture';

  @override
  String get dictionTogether => 'Lire avec Élo';

  @override
  String get dictionAudioError =>
      'Audio indisponible. Tu peux continuer sans la voix.';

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
      'Tes discours lus, tes phrases travaillées, tes enregistrements, tes favoris et tes réglages seront effacés. C\'est définitif.';

  @override
  String get meWipeConfirm => 'Effacer';

  @override
  String get meWipeCancel => 'Annuler';

  @override
  String get meWipeDone => 'Données effacées';

  @override
  String get meFooter => 'Elokent · version MVP';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingWelcomeKicker => 'Bienvenue sur Elokent';

  @override
  String get onboardingWelcomeStart => 'Lis comme les ';

  @override
  String get onboardingWelcomeWord => 'grands';

  @override
  String get onboardingWelcomeEnd => ' orateurs.';

  @override
  String get onboardingWelcomeLead =>
      'Hugo, Jaurès, Lincoln, Marie Curie… Entraîne-toi à voix haute sur leurs vrais discours, au prompteur, à ton rythme.';

  @override
  String get onboardingFeatSpeeches => 'Vrais discours';

  @override
  String get onboardingFeatSpeechesBody => 'libres de droits';

  @override
  String get onboardingFeatDiction => 'Diction';

  @override
  String get onboardingFeatDictionBody => 'syllabe par syllabe';

  @override
  String get onboardingFeatOffline => 'Sans compte';

  @override
  String get onboardingFeatOfflineBody => 'hors ligne';

  @override
  String get onboardingLevelTitle => 'Lis une phrase à voix haute.';

  @override
  String get onboardingLevelBody =>
      'Choisis le niveau où tu te sens à l’aise. Tu pourras changer plus tard.';

  @override
  String onboardingLevelWpm(int wpm) {
    return '$wpm MPM';
  }

  @override
  String get onboardingSampleBeginner =>
      'Avant même le premier mot, il y a le silence.';

  @override
  String get onboardingSampleBeginnerBy => 'Elokent';

  @override
  String get onboardingSampleIntermediate =>
      'La grandeur des actions humaines se mesure à l’inspiration qui les fait naître.';

  @override
  String get onboardingSampleIntermediateBy => 'Louis Pasteur, 1882';

  @override
  String get onboardingSampleAdvanced =>
      'Je suis de ceux qui pensent et qui affirment qu’on peut détruire la misère.';

  @override
  String get onboardingSampleAdvancedBy => 'Victor Hugo, 1849';

  @override
  String get onboardingSampleExpert =>
      'Les pays libres sont ceux où les droits de l’homme sont respectés, et où, par conséquent, les lois sont justes.';

  @override
  String get onboardingSampleExpertBy => 'Maximilien de Robespierre, 1791';

  @override
  String get onboardingThemesTitle => 'Qu’est-ce qui te fait vibrer ?';

  @override
  String get onboardingThemesBody =>
      'Choisis quelques thèmes : on te proposera d’abord ces discours.';

  @override
  String get voTitle => 'Discours en anglais (VO)';

  @override
  String get voBody => 'Lincoln, Douglass, Pankhurst… dans leur langue';

  @override
  String get onboardingGo => 'C’est parti';

  @override
  String onboardingGoThemes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'C’est parti · $count thèmes',
      one: 'C’est parti · 1 thème',
    );
    return '$_temp0';
  }

  @override
  String get onboardingNoAccount =>
      'Aucun compte requis · fonctionne hors ligne';

  @override
  String get meExport => 'Exporter mes préférences';

  @override
  String get meExportDone => 'Préférences copiées dans le presse-papiers';

  @override
  String get prepStep1 => 'Préparation du discours…';

  @override
  String get prepStep2 => 'Je règle le prompteur…';

  @override
  String get prepStep3 => 'Échauffe ta voix…';

  @override
  String get prepStep4 => 'C’est à toi !';

  @override
  String get prepSkip => 'Toucher pour passer';

  @override
  String get teleprompterResume => 'Reprendre';

  @override
  String get teleprompterRewind => '−5 s';

  @override
  String get teleprompterRewindTooltip => 'Reculer de 5 secondes';

  @override
  String get teleprompterSettings => 'Réglages';

  @override
  String get teleprompterSettingsTitle => 'Réglages du prompteur';

  @override
  String get teleprompterSpeedSection => 'Rythme de lecture';

  @override
  String get teleprompterRecommended => 'Conseillé';

  @override
  String get teleprompterAidSection => 'Accompagnement pédagogique';

  @override
  String get teleprompterAidGuided => 'Guidé';

  @override
  String get teleprompterAidMinimal => 'Épuré';

  @override
  String get teleprompterAidStage => 'Scène';

  @override
  String get teleprompterAidGuidedDesc =>
      'Ton actif, souffle, pauses, silences et emphase';

  @override
  String get teleprompterAidMinimalDesc =>
      'Ton actif et mots mis en valeur uniquement';

  @override
  String get teleprompterAidStageDesc =>
      'Texte nu, conditions réelles sans repère';

  @override
  String get teleprompterTypographySection => 'Confort visuel';

  @override
  String get teleprompterFontSize => 'Taille du texte';

  @override
  String get teleprompterFontNunito => 'Nunito';

  @override
  String get teleprompterFontSerif => 'Serif';

  @override
  String get teleprompterMargins => 'Colonne concentrée';

  @override
  String get teleprompterMarginsBody =>
      'Réduit la largeur des lignes pour limiter les mouvements oculaires';

  @override
  String get teleprompterStageSection => 'Options de scène';

  @override
  String get teleprompterCountdown => 'Décompte 3 · 2 · 1';

  @override
  String get teleprompterCountdownBody =>
      'Laisse 3 secondes pour poser sa respiration au départ';

  @override
  String get teleprompterCountdownHint => 'Respire… toucher pour démarrer';

  @override
  String get teleprompterMirror => 'Mode miroir';

  @override
  String get teleprompterMirrorBody =>
      'Inverse le texte horizontalement (trépied / vitre prompteur)';

  @override
  String get teleprompterHaptics => 'Repères haptiques';

  @override
  String get teleprompterHapticsBody =>
      'Légère vibration aux changements de ton';

  @override
  String get teleprompterRecord => 'S’enregistrer';

  @override
  String get teleprompterRecordingOn => 'Micro actif';

  @override
  String get teleprompterRecordingReady => 'Micro prêt';

  @override
  String get teleprompterMicDenied =>
      'Micro refusé : tu peux lire normalement sans enregistrement.';

  @override
  String get teleprompterMicError => 'Micro indisponible sur cet appareil.';

  @override
  String get teleprompterSlowingSilence => 'Silence';

  @override
  String get teleprompterTapToPause => 'Touchez le texte pour mettre en pause';

  @override
  String get teleprompterDebriefTitle => 'Belle lecture !';

  @override
  String get teleprompterDebriefSubtitle => 'Tu es allé au bout du discours.';

  @override
  String get teleprompterDebriefDuration => 'Temps de lecture';

  @override
  String get teleprompterDebriefPace => 'Débit moyen';

  @override
  String get teleprompterDebriefReplay => 'Réécouter ma voix';

  @override
  String get teleprompterDebriefReplayPause => 'Mettre en pause';

  @override
  String get teleprompterDebriefSaved =>
      'Enregistrement conservé sur cet appareil';

  @override
  String get teleprompterDebriefDeleteTake => 'Supprimer l’enregistrement';

  @override
  String get teleprompterDebriefDeleted => 'Enregistrement supprimé';

  @override
  String get teleprompterDebriefFeeling => 'Comment tu t’es senti ?';

  @override
  String get teleprompterDebriefRatingLow => 'À retravailler';

  @override
  String get teleprompterDebriefRatingMid => 'En progrès';

  @override
  String get teleprompterDebriefRatingHigh => 'À l’aise';

  @override
  String get teleprompterDebriefSuggestionMinimal =>
      'Prêt à retenter en mode Épuré ?';

  @override
  String get teleprompterDebriefSuggestionStage =>
      'Prêt à retenter en mode Scène ?';

  @override
  String get teleprompterDebriefReplaySpeech => 'Relire';

  @override
  String get teleprompterDebriefDone => 'Terminer';
}
