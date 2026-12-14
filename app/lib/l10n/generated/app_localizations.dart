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

  /// No description provided for @onboardingStorageInUse.
  ///
  /// In fr, this message translates to:
  /// **'Elokent est ouvert dans un autre onglet. Ferme cet onglet, puis réessaie.'**
  String get onboardingStorageInUse;

  /// No description provided for @onboardingBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get onboardingBack;

  /// No description provided for @onboardingContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get onboardingContinue;

  /// No description provided for @onboardingStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingStart;

  /// No description provided for @onboardingStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape {step} sur 3'**
  String onboardingStep(int step);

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

  /// No description provided for @navOrators.
  ///
  /// In fr, this message translates to:
  /// **'Orateurs'**
  String get navOrators;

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

  /// No description provided for @speechesHeroSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Des discours inspirants pour progresser, à ton rythme.'**
  String get speechesHeroSubtitle;

  /// No description provided for @speechesTagline.
  ///
  /// In fr, this message translates to:
  /// **'Parle. Ose. Progresse.'**
  String get speechesTagline;

  /// No description provided for @speechesSearchTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get speechesSearchTooltip;

  /// No description provided for @speechesSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un discours ou un orateur…'**
  String get speechesSearchHint;

  /// No description provided for @speechesSearchEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat pour cette recherche.'**
  String get speechesSearchEmpty;

  /// No description provided for @speechesFavoritesTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get speechesFavoritesTooltip;

  /// No description provided for @speechesProfileTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get speechesProfileTooltip;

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

  /// No description provided for @filtersCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get filtersCategory;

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

  /// No description provided for @categoryIa.
  ///
  /// In fr, this message translates to:
  /// **'IA'**
  String get categoryIa;

  /// No description provided for @categoryClassique.
  ///
  /// In fr, this message translates to:
  /// **'Classique'**
  String get categoryClassique;

  /// No description provided for @categoryPlaidoyer.
  ///
  /// In fr, this message translates to:
  /// **'Plaidoyer'**
  String get categoryPlaidoyer;

  /// No description provided for @categoryInspiration.
  ///
  /// In fr, this message translates to:
  /// **'Inspiration'**
  String get categoryInspiration;

  /// No description provided for @categoryStorytelling.
  ///
  /// In fr, this message translates to:
  /// **'Récit'**
  String get categoryStorytelling;

  /// No description provided for @categoryProfessionnel.
  ///
  /// In fr, this message translates to:
  /// **'Professionnel'**
  String get categoryProfessionnel;

  /// No description provided for @categoryEsprit.
  ///
  /// In fr, this message translates to:
  /// **'Éloquence'**
  String get categoryEsprit;

  /// No description provided for @speechesQuickAi.
  ///
  /// In fr, this message translates to:
  /// **'Discours IA'**
  String get speechesQuickAi;

  /// No description provided for @speechAiBadge.
  ///
  /// In fr, this message translates to:
  /// **'IA'**
  String get speechAiBadge;

  /// No description provided for @speechAiLong.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie IA · Discours complet'**
  String get speechAiLong;

  /// No description provided for @speechComplete.
  ///
  /// In fr, this message translates to:
  /// **'Discours complet'**
  String get speechComplete;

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

  /// No description provided for @dictionExample.
  ///
  /// In fr, this message translates to:
  /// **'Écouter l’exemple'**
  String get dictionExample;

  /// No description provided for @dictionVoice.
  ///
  /// In fr, this message translates to:
  /// **'Voix d’Élo pendant ma lecture'**
  String get dictionVoice;

  /// No description provided for @dictionTogether.
  ///
  /// In fr, this message translates to:
  /// **'Lire avec Élo'**
  String get dictionTogether;

  /// No description provided for @dictionAudioError.
  ///
  /// In fr, this message translates to:
  /// **'Audio indisponible. Tu peux continuer sans la voix.'**
  String get dictionAudioError;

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
  /// **'Tes discours lus, tes phrases travaillées, tes enregistrements, tes favoris et tes réglages seront effacés. C\'est définitif.'**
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

  /// No description provided for @onboardingSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get onboardingSkip;

  /// No description provided for @onboardingWelcomeKicker.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Elokent'**
  String get onboardingWelcomeKicker;

  /// No description provided for @onboardingWelcomeStart.
  ///
  /// In fr, this message translates to:
  /// **'Lis comme les '**
  String get onboardingWelcomeStart;

  /// No description provided for @onboardingWelcomeWord.
  ///
  /// In fr, this message translates to:
  /// **'grands'**
  String get onboardingWelcomeWord;

  /// No description provided for @onboardingWelcomeEnd.
  ///
  /// In fr, this message translates to:
  /// **' orateurs.'**
  String get onboardingWelcomeEnd;

  /// No description provided for @onboardingWelcomeLead.
  ///
  /// In fr, this message translates to:
  /// **'Hugo, Jaurès, Lincoln, Marie Curie… Entraîne-toi à voix haute sur leurs vrais discours, au prompteur, à ton rythme.'**
  String get onboardingWelcomeLead;

  /// No description provided for @onboardingFeatSpeeches.
  ///
  /// In fr, this message translates to:
  /// **'Vrais discours'**
  String get onboardingFeatSpeeches;

  /// No description provided for @onboardingFeatSpeechesBody.
  ///
  /// In fr, this message translates to:
  /// **'libres de droits'**
  String get onboardingFeatSpeechesBody;

  /// No description provided for @onboardingFeatDiction.
  ///
  /// In fr, this message translates to:
  /// **'Diction'**
  String get onboardingFeatDiction;

  /// No description provided for @onboardingFeatDictionBody.
  ///
  /// In fr, this message translates to:
  /// **'syllabe par syllabe'**
  String get onboardingFeatDictionBody;

  /// No description provided for @onboardingFeatOffline.
  ///
  /// In fr, this message translates to:
  /// **'Sans compte'**
  String get onboardingFeatOffline;

  /// No description provided for @onboardingFeatOfflineBody.
  ///
  /// In fr, this message translates to:
  /// **'hors ligne'**
  String get onboardingFeatOfflineBody;

  /// No description provided for @onboardingLevelTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lis une phrase à voix haute.'**
  String get onboardingLevelTitle;

  /// No description provided for @onboardingLevelBody.
  ///
  /// In fr, this message translates to:
  /// **'Choisis le niveau où tu te sens à l’aise. Tu pourras changer plus tard.'**
  String get onboardingLevelBody;

  /// No description provided for @onboardingLevelWpm.
  ///
  /// In fr, this message translates to:
  /// **'{wpm} MPM'**
  String onboardingLevelWpm(int wpm);

  /// No description provided for @onboardingSampleBeginner.
  ///
  /// In fr, this message translates to:
  /// **'Avant même le premier mot, il y a le silence.'**
  String get onboardingSampleBeginner;

  /// No description provided for @onboardingSampleBeginnerBy.
  ///
  /// In fr, this message translates to:
  /// **'Elokent'**
  String get onboardingSampleBeginnerBy;

  /// No description provided for @onboardingSampleIntermediate.
  ///
  /// In fr, this message translates to:
  /// **'La grandeur des actions humaines se mesure à l’inspiration qui les fait naître.'**
  String get onboardingSampleIntermediate;

  /// No description provided for @onboardingSampleIntermediateBy.
  ///
  /// In fr, this message translates to:
  /// **'Louis Pasteur, 1882'**
  String get onboardingSampleIntermediateBy;

  /// No description provided for @onboardingSampleAdvanced.
  ///
  /// In fr, this message translates to:
  /// **'Je suis de ceux qui pensent et qui affirment qu’on peut détruire la misère.'**
  String get onboardingSampleAdvanced;

  /// No description provided for @onboardingSampleAdvancedBy.
  ///
  /// In fr, this message translates to:
  /// **'Victor Hugo, 1849'**
  String get onboardingSampleAdvancedBy;

  /// No description provided for @onboardingSampleExpert.
  ///
  /// In fr, this message translates to:
  /// **'Les pays libres sont ceux où les droits de l’homme sont respectés, et où, par conséquent, les lois sont justes.'**
  String get onboardingSampleExpert;

  /// No description provided for @onboardingSampleExpertBy.
  ///
  /// In fr, this message translates to:
  /// **'Maximilien de Robespierre, 1791'**
  String get onboardingSampleExpertBy;

  /// No description provided for @onboardingThemesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Qu’est-ce qui te fait vibrer ?'**
  String get onboardingThemesTitle;

  /// No description provided for @onboardingThemesBody.
  ///
  /// In fr, this message translates to:
  /// **'Choisis quelques thèmes : on te proposera d’abord ces discours.'**
  String get onboardingThemesBody;

  /// No description provided for @voTitle.
  ///
  /// In fr, this message translates to:
  /// **'Discours en anglais (VO)'**
  String get voTitle;

  /// No description provided for @voBody.
  ///
  /// In fr, this message translates to:
  /// **'Lincoln, Douglass, Pankhurst… dans leur langue'**
  String get voBody;

  /// No description provided for @onboardingGo.
  ///
  /// In fr, this message translates to:
  /// **'C’est parti'**
  String get onboardingGo;

  /// No description provided for @onboardingGoThemes.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{C’est parti · 1 thème} other{C’est parti · {count} thèmes}}'**
  String onboardingGoThemes(int count);

  /// No description provided for @onboardingNoAccount.
  ///
  /// In fr, this message translates to:
  /// **'Aucun compte requis · fonctionne hors ligne'**
  String get onboardingNoAccount;

  /// No description provided for @meExport.
  ///
  /// In fr, this message translates to:
  /// **'Exporter mes préférences'**
  String get meExport;

  /// No description provided for @meExportDone.
  ///
  /// In fr, this message translates to:
  /// **'Préférences copiées dans le presse-papiers'**
  String get meExportDone;

  /// No description provided for @prepStep1.
  ///
  /// In fr, this message translates to:
  /// **'Préparation du discours…'**
  String get prepStep1;

  /// No description provided for @prepStep2.
  ///
  /// In fr, this message translates to:
  /// **'Je règle le prompteur…'**
  String get prepStep2;

  /// No description provided for @prepStep3.
  ///
  /// In fr, this message translates to:
  /// **'Échauffe ta voix…'**
  String get prepStep3;

  /// No description provided for @prepStep4.
  ///
  /// In fr, this message translates to:
  /// **'C’est à toi !'**
  String get prepStep4;

  /// No description provided for @prepSkip.
  ///
  /// In fr, this message translates to:
  /// **'Toucher pour passer'**
  String get prepSkip;

  /// No description provided for @teleprompterResume.
  ///
  /// In fr, this message translates to:
  /// **'Reprendre'**
  String get teleprompterResume;

  /// No description provided for @teleprompterRewind.
  ///
  /// In fr, this message translates to:
  /// **'−5 s'**
  String get teleprompterRewind;

  /// No description provided for @teleprompterRewindTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Reculer de 5 secondes'**
  String get teleprompterRewindTooltip;

  /// No description provided for @teleprompterSettings.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get teleprompterSettings;

  /// No description provided for @teleprompterSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Réglages du prompteur'**
  String get teleprompterSettingsTitle;

  /// No description provided for @teleprompterSpeedSection.
  ///
  /// In fr, this message translates to:
  /// **'Rythme de lecture'**
  String get teleprompterSpeedSection;

  /// No description provided for @teleprompterRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Conseillé'**
  String get teleprompterRecommended;

  /// No description provided for @teleprompterAidSection.
  ///
  /// In fr, this message translates to:
  /// **'Accompagnement pédagogique'**
  String get teleprompterAidSection;

  /// No description provided for @teleprompterAidGuided.
  ///
  /// In fr, this message translates to:
  /// **'Guidé'**
  String get teleprompterAidGuided;

  /// No description provided for @teleprompterAidMinimal.
  ///
  /// In fr, this message translates to:
  /// **'Épuré'**
  String get teleprompterAidMinimal;

  /// No description provided for @teleprompterAidStage.
  ///
  /// In fr, this message translates to:
  /// **'Scène'**
  String get teleprompterAidStage;

  /// No description provided for @teleprompterAidGuidedDesc.
  ///
  /// In fr, this message translates to:
  /// **'Ton actif, souffle, pauses, silences et emphase'**
  String get teleprompterAidGuidedDesc;

  /// No description provided for @teleprompterAidMinimalDesc.
  ///
  /// In fr, this message translates to:
  /// **'Ton actif et mots mis en valeur uniquement'**
  String get teleprompterAidMinimalDesc;

  /// No description provided for @teleprompterAidStageDesc.
  ///
  /// In fr, this message translates to:
  /// **'Texte nu, conditions réelles sans repère'**
  String get teleprompterAidStageDesc;

  /// No description provided for @teleprompterTypographySection.
  ///
  /// In fr, this message translates to:
  /// **'Confort visuel'**
  String get teleprompterTypographySection;

  /// No description provided for @teleprompterFontSize.
  ///
  /// In fr, this message translates to:
  /// **'Taille du texte'**
  String get teleprompterFontSize;

  /// No description provided for @teleprompterFontNunito.
  ///
  /// In fr, this message translates to:
  /// **'Nunito'**
  String get teleprompterFontNunito;

  /// No description provided for @teleprompterFontSerif.
  ///
  /// In fr, this message translates to:
  /// **'Serif'**
  String get teleprompterFontSerif;

  /// No description provided for @teleprompterMargins.
  ///
  /// In fr, this message translates to:
  /// **'Colonne concentrée'**
  String get teleprompterMargins;

  /// No description provided for @teleprompterMarginsBody.
  ///
  /// In fr, this message translates to:
  /// **'Réduit la largeur des lignes pour limiter les mouvements oculaires'**
  String get teleprompterMarginsBody;

  /// No description provided for @teleprompterStageSection.
  ///
  /// In fr, this message translates to:
  /// **'Options de scène'**
  String get teleprompterStageSection;

  /// No description provided for @teleprompterCountdown.
  ///
  /// In fr, this message translates to:
  /// **'Décompte 3 · 2 · 1'**
  String get teleprompterCountdown;

  /// No description provided for @teleprompterCountdownBody.
  ///
  /// In fr, this message translates to:
  /// **'Laisse 3 secondes pour poser sa respiration au départ'**
  String get teleprompterCountdownBody;

  /// No description provided for @teleprompterCountdownHint.
  ///
  /// In fr, this message translates to:
  /// **'Respire… toucher pour démarrer'**
  String get teleprompterCountdownHint;

  /// No description provided for @teleprompterMirror.
  ///
  /// In fr, this message translates to:
  /// **'Mode miroir'**
  String get teleprompterMirror;

  /// No description provided for @teleprompterMirrorBody.
  ///
  /// In fr, this message translates to:
  /// **'Inverse le texte horizontalement (trépied / vitre prompteur)'**
  String get teleprompterMirrorBody;

  /// No description provided for @teleprompterHaptics.
  ///
  /// In fr, this message translates to:
  /// **'Repères haptiques'**
  String get teleprompterHaptics;

  /// No description provided for @teleprompterHapticsBody.
  ///
  /// In fr, this message translates to:
  /// **'Légère vibration aux changements de ton'**
  String get teleprompterHapticsBody;

  /// No description provided for @teleprompterRecord.
  ///
  /// In fr, this message translates to:
  /// **'S’enregistrer'**
  String get teleprompterRecord;

  /// No description provided for @teleprompterRecordingOn.
  ///
  /// In fr, this message translates to:
  /// **'Micro actif'**
  String get teleprompterRecordingOn;

  /// No description provided for @teleprompterRecordingReady.
  ///
  /// In fr, this message translates to:
  /// **'Micro prêt'**
  String get teleprompterRecordingReady;

  /// No description provided for @teleprompterMicDenied.
  ///
  /// In fr, this message translates to:
  /// **'Micro refusé : tu peux lire normalement sans enregistrement.'**
  String get teleprompterMicDenied;

  /// No description provided for @teleprompterMicError.
  ///
  /// In fr, this message translates to:
  /// **'Micro indisponible sur cet appareil.'**
  String get teleprompterMicError;

  /// No description provided for @teleprompterSlowingSilence.
  ///
  /// In fr, this message translates to:
  /// **'Silence'**
  String get teleprompterSlowingSilence;

  /// No description provided for @teleprompterTapToPause.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le texte pour mettre en pause'**
  String get teleprompterTapToPause;

  /// No description provided for @teleprompterDebriefTitle.
  ///
  /// In fr, this message translates to:
  /// **'Belle lecture !'**
  String get teleprompterDebriefTitle;

  /// No description provided for @teleprompterDebriefSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tu es allé au bout du discours.'**
  String get teleprompterDebriefSubtitle;

  /// No description provided for @teleprompterDebriefDuration.
  ///
  /// In fr, this message translates to:
  /// **'Temps de lecture'**
  String get teleprompterDebriefDuration;

  /// No description provided for @teleprompterDebriefPace.
  ///
  /// In fr, this message translates to:
  /// **'Débit moyen'**
  String get teleprompterDebriefPace;

  /// No description provided for @teleprompterDebriefReplay.
  ///
  /// In fr, this message translates to:
  /// **'Réécouter ma voix'**
  String get teleprompterDebriefReplay;

  /// No description provided for @teleprompterDebriefReplayPause.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en pause'**
  String get teleprompterDebriefReplayPause;

  /// No description provided for @teleprompterDebriefSaved.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement conservé sur cet appareil'**
  String get teleprompterDebriefSaved;

  /// No description provided for @teleprompterDebriefDeleteTake.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l’enregistrement'**
  String get teleprompterDebriefDeleteTake;

  /// No description provided for @teleprompterDebriefDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement supprimé'**
  String get teleprompterDebriefDeleted;

  /// No description provided for @teleprompterDebriefFeeling.
  ///
  /// In fr, this message translates to:
  /// **'Comment tu t’es senti ?'**
  String get teleprompterDebriefFeeling;

  /// No description provided for @teleprompterDebriefRatingLow.
  ///
  /// In fr, this message translates to:
  /// **'À retravailler'**
  String get teleprompterDebriefRatingLow;

  /// No description provided for @teleprompterDebriefRatingMid.
  ///
  /// In fr, this message translates to:
  /// **'En progrès'**
  String get teleprompterDebriefRatingMid;

  /// No description provided for @teleprompterDebriefRatingHigh.
  ///
  /// In fr, this message translates to:
  /// **'À l’aise'**
  String get teleprompterDebriefRatingHigh;

  /// No description provided for @teleprompterDebriefSuggestionMinimal.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à retenter en mode Épuré ?'**
  String get teleprompterDebriefSuggestionMinimal;

  /// No description provided for @teleprompterDebriefSuggestionStage.
  ///
  /// In fr, this message translates to:
  /// **'Prêt à retenter en mode Scène ?'**
  String get teleprompterDebriefSuggestionStage;

  /// No description provided for @teleprompterDebriefReplaySpeech.
  ///
  /// In fr, this message translates to:
  /// **'Relire'**
  String get teleprompterDebriefReplaySpeech;

  /// No description provided for @teleprompterDebriefDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get teleprompterDebriefDone;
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
