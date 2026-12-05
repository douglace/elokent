import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/exercises/presentation/exercises_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/progress/presentation/profile_screen.dart';
import '../../features/quotes/presentation/culture_screen.dart';
import '../../features/speeches/presentation/speeches_screen.dart';
import '../../features/teleprompter/presentation/teleprompter_screen.dart';
import '../../l10n/generated/app_localizations.dart';

const String _demoSpeechContent = '''
> [Ton : calme, posé et bienveillant]

[respire] Avant même le premier mot, [pause] il y a le **silence**. [silence]
Beaucoup pensent qu'il faut parler vite pour paraître sûr de soi. [pause] C'est l'**inverse**.

[respire] Quand vous ralentissez, vous offrez à vos idées le temps d'exister. [pause] Quand vous articulez chaque fin de phrase, votre voix devient **claire**, **stable** et **rassurante**.

[respire] Aujourd'hui, n'essayez pas d'impressionner. [pause] Essayez simplement d'être **présent** [pause] — un mot après l'autre. [silence]
''';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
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
                path: '/exercises',
                builder: (context, state) => const ExercisesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/culture',
                builder: (context, state) => const CultureScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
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
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home),
            label: l10n.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.menu_book_outlined),
            selectedIcon: const Icon(Icons.menu_book),
            label: l10n.navSpeeches,
          ),
          NavigationDestination(
            icon: const Icon(Icons.graphic_eq_outlined),
            selectedIcon: const Icon(Icons.graphic_eq),
            label: l10n.navExercises,
          ),
          NavigationDestination(
            icon: const Icon(Icons.auto_stories_outlined),
            selectedIcon: const Icon(Icons.auto_stories),
            label: l10n.navCulture,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}
