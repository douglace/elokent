import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/onboarding_screen.dart';
import '../../features/exercises/presentation/exercises_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/progress/presentation/profile_screen.dart';
import '../../features/speeches/presentation/speeches_screen.dart';
import '../../features/speeches/presentation/studio_screen.dart';
import '../../features/teleprompter/presentation/teleprompter_screen.dart';
import '../../l10n/generated/app_localizations.dart';
import '../data/local_providers.dart';

const String _demoSpeechContent = '''
> [Ton : calme, posé et bienveillant]

[respire] Avant même le premier mot, [pause] il y a le **silence**. [silence]
Beaucoup pensent qu'il faut parler vite pour paraître sûr de soi. [pause] C'est l'**inverse**.

[respire] Quand tu ralentis, tu offres à tes idées le temps d'exister. [pause] Quand tu articules chaque fin de phrase, ta voix devient **claire**, **stable** et **rassurante**.

[respire] Aujourd'hui, n'essaie pas d'impressionner. [pause] Essaie simplement d'être **présent** [pause] — un mot après l'autre. [silence]
''';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(preferencesProvider, (_, _) => refresh.value++);
  final router = GoRouter(
    initialLocation: '/today',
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
      return '/today';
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
                path: '/today',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/academy',
                builder: (context, state) => const SpeechesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/studio',
                builder: (context, state) => const StudioScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/training',
                builder: (context, state) => const ExercisesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/progress',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/teleprompter/:slug',
        builder: (context, state) {
          return const TeleprompterScreen(
            title: 'Oser poser sa voix',
            author: 'Elokent (Original)',
            content: _demoSpeechContent,
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  ref.onDispose(refresh.dispose);
  return router;
});

class _AppShellScaffold extends StatelessWidget {
  const _AppShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.wb_sunny_outlined),
            selectedIcon: const Icon(Icons.wb_sunny_rounded),
            label: l10n.navToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.school_outlined),
            selectedIcon: const Icon(Icons.school_rounded),
            label: l10n.navAcademy,
          ),
          NavigationDestination(
            icon: const Icon(Icons.mic_none_rounded),
            selectedIcon: const Icon(Icons.mic_rounded),
            label: l10n.navStudio,
          ),
          NavigationDestination(
            icon: const Icon(Icons.graphic_eq_outlined),
            selectedIcon: const Icon(Icons.graphic_eq_rounded),
            label: l10n.navTraining,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: l10n.navProgress,
          ),
        ],
      ),
    );
  }
}
