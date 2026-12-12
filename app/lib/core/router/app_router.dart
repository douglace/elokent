import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/diction/presentation/diction_screen.dart';
import '../../features/diction/presentation/guided_reading_screen.dart';
import '../../features/profile/presentation/me_screen.dart';
import '../../features/speeches/presentation/speeches_screen.dart';
import '../../features/speeches/data/catalog_providers.dart';
import '../../features/speeches/presentation/orator_screen.dart';
import '../../features/speeches/presentation/orators_screen.dart';
import '../../features/speeches/presentation/speech_detail_screen.dart';
import '../../features/speeches/presentation/speech_widgets.dart';
import '../../features/teleprompter/domain/eloquence_markup_parser.dart';
import '../../features/teleprompter/presentation/speech_prep_screen.dart';
import '../../features/teleprompter/presentation/teleprompter_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../data/local_providers.dart';
import '../domain/models.dart';
import '../widgets/elokent_floating_nav.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(preferencesProvider, (_, _) => refresh.value++);
  final router = GoRouter(
    initialLocation: '/speeches',
    refreshListenable: refresh,
    redirect: (_, state) {
      final preferences = ref.read(preferencesProvider);
      final onboarding = state.matchedLocation == '/onboarding';
      final destination = state.uri.queryParameters['next'];
      // Une relecture après un réglage garde la valeur précédente : seul
      // un état sans valeur (premier chargement, erreur) passe par l'accueil.
      if (!preferences.hasValue || preferences.hasError) {
        return onboarding
            ? null
            : Uri(
                path: '/onboarding',
                queryParameters: {'next': state.uri.toString()},
              ).toString();
      }
      if (preferences.valueOrNull == null) {
        return onboarding && destination == null ? null : '/onboarding';
      }
      if (!onboarding) return null;
      final next = Uri.tryParse(destination ?? '');
      if (next != null &&
          !next.hasScheme &&
          !next.hasAuthority &&
          next.path.startsWith('/') &&
          next.path != '/onboarding') {
        return next.toString();
      }
      return '/speeches';
    },
    routes: [
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/speeches',
                builder: (context, state) => const SpeechesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/diction',
                builder: (context, state) => const DictionScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/orators',
                builder: (context, state) => const OratorsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/me',
                builder: (context, state) => const MeScreen(),
              ),
            ],
          ),
        ],
      ),
      // Les fiches s'ouvrent par-dessus les onglets, sans barre de navigation.
      GoRoute(
        path: '/speeches/:slug',
        builder: (context, state) =>
            SpeechDetailScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/diction/:slug',
        builder: (context, state) =>
            GuidedReadingScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/orators/:slug',
        builder: (context, state) =>
            OratorScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        path: '/teleprompter/:slug',
        builder: (context, state) =>
            _SpeechTeleprompter(slug: state.pathParameters['slug']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.onDispose(refresh.dispose);
  return router;
});

class _SpeechTeleprompter extends ConsumerStatefulWidget {
  const _SpeechTeleprompter({required this.slug});

  final String slug;

  @override
  ConsumerState<_SpeechTeleprompter> createState() =>
      _SpeechTeleprompterState();
}

class _SpeechTeleprompterState extends ConsumerState<_SpeechTeleprompter> {
  /// Faux tant qu'Élo prépare la lecture.
  bool _ready = false;
  int _lastSeconds = 0;

  // Lu une fois à l'ouverture : un réglage changé ailleurs ne doit pas
  // interrompre une lecture en cours.
  late final _preferences = ref.read(preferencesProvider).valueOrNull;

  PromptAidLevel _parseAidLevel(Preferences? prefs) {
    final raw = prefs?.effectiveAidLevel;
    return PromptAidLevel.values
            .where((value) => value.name == raw)
            .firstOrNull ??
        PromptAidLevel.guided;
  }

  @override
  Widget build(BuildContext context) {
    return CatalogBuilder(
      builder: (context, catalog) {
        final speech = catalog.speech(widget.slug);
        if (speech == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.search_off_rounded,
              title: AppLocalizations.of(context)!.speechesNotFound,
            ),
          );
        }
        if (!_ready) {
          return SpeechPrepScreen(
            title: speech.title,
            author: speech.author,
            onDone: () => setState(() => _ready = true),
          );
        }
        final takeSlug = 'speech:${speech.slug}';
        return TeleprompterScreen(
          title: speech.title,
          author: speech.author,
          content: speech.content,
          initialWpm: speech.wpm,
          recommendedWpm: speech.wpm,
          initialFontSize: _preferences?.fontSize ?? 28,
          initialShowMarkers: _preferences?.showMarks ?? true,
          initialAidLevel: _parseAidLevel(_preferences),
          initialUseSerif: _preferences?.useSerif ?? false,
          initialNarrowMargins: _preferences?.narrowMargins ?? false,
          initialCountdown: _preferences?.countdown ?? false,
          initialMirrorMode: _preferences?.mirrorMode ?? false,
          initialHapticCues: _preferences?.hapticCues ?? true,
          onSettingsChanged: (settings) {
            final current =
                ref.read(preferencesProvider).valueOrNull ??
                const Preferences();
            updatePreferences(
              ref,
              current.copyWith(
                fontSize: settings.fontSize,
                showMarks: settings.aidLevel != PromptAidLevel.stage,
                aidLevel: settings.aidLevel.name,
                useSerif: settings.useSerif,
                narrowMargins: settings.narrowMargins,
                countdown: settings.countdown,
                mirrorMode: settings.mirrorMode,
                hapticCues: settings.hapticCues,
              ),
            );
          },
          onFinished: (seconds) {
            _lastSeconds = seconds;
            markSpeechRead(ref, speech, seconds);
          },
          onRatingSelected: (rating) {
            markSpeechRead(ref, speech, _lastSeconds, rating: rating);
          },
          onRecordingSaved: (wav) async {
            await ref.read(localStoreProvider).addTake(takeSlug, wav);
            ref.invalidate(takesProvider);
          },
          onRecordingDeleted: () async {
            final store = ref.read(localStoreProvider);
            final takes = await store.listTakes();
            final latest = takes
                .where((t) => t.slug == takeSlug && t.latest)
                .firstOrNull;
            if (latest != null) {
              await store.deleteTake(latest.id);
              ref.invalidate(takesProvider);
            }
          },
        );
      },
    );
  }
}

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: ElokentFloatingNav(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        items: [
          ElokentNavItem(
            icon: Icons.menu_book_rounded,
            label: l10n.navSpeeches,
          ),
          ElokentNavItem(
            icon: Icons.record_voice_over_rounded,
            label: l10n.navDiction,
          ),
          ElokentNavItem(
            icon: Icons.groups_rounded,
            label: l10n.navOrators,
          ),
          ElokentNavItem(icon: Icons.person_rounded, label: l10n.navMe),
        ],
      ),
    );
  }
}
