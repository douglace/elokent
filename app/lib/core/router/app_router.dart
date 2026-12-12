import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/exercises/presentation/exercises_screen.dart';
import '../../features/progress/presentation/profile_screen.dart';
import '../../features/speeches/presentation/speeches_screen.dart';
import '../../features/speeches/data/catalog_providers.dart';
import '../../features/speeches/presentation/orator_screen.dart';
import '../../features/speeches/presentation/orators_screen.dart';
import '../../features/speeches/presentation/speech_detail_screen.dart';
import '../../features/speeches/presentation/speech_widgets.dart';
import '../../features/teleprompter/presentation/teleprompter_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../data/local_providers.dart';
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
      if (preferences.isLoading || preferences.hasError) {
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
                builder: (context, state) => const ExercisesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/me',
                builder: (context, state) => const ProfileScreen(),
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
      GoRoute(path: '/orators', builder: (_, _) => const OratorsScreen()),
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

class _SpeechTeleprompter extends ConsumerWidget {
  const _SpeechTeleprompter({required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return CatalogBuilder(
      builder: (context, catalog) {
        final speech = catalog.speech(slug);
        if (speech == null) {
          return Scaffold(
            appBar: AppBar(),
            body: EmptyState(
              icon: Icons.search_off_rounded,
              title: AppLocalizations.of(context)!.speechesNotFound,
            ),
          );
        }
        return TeleprompterScreen(
          title: speech.title,
          author: speech.author,
          content: speech.content,
          initialWpm: speech.wpm,
          onFinished: (seconds) => markSpeechRead(ref, speech, seconds),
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
          ElokentNavItem(icon: Icons.person_rounded, label: l10n.navMe),
        ],
      ),
    );
  }
}
