import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../l10n/generated/app_localizations.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final minutes =
        ref.watch(preferencesProvider).valueOrNull?.dailyMinutes ?? 5;
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    return Scaffold(
      appBar: AppBar(title: const ElokentLogoLockup(symbolSize: 36)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: palette.brandSoft,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: palette.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const EloMascot(
                      size: 56,
                      expression: EloExpression.encouraging,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.appTagline,
                            style: theme.textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.homeDailyRoutineSubtitle(minutes),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ElokentPrimaryButton(
                  label: l10n.homeStartSession,
                  icon: Icons.play_arrow_rounded,
                  expand: true,
                  onPressed: () => context.push('/teleprompter/demo'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        size: 20,
                        color: palette.brandStrong,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n.homeQuoteOfTheDay,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: palette.brandStrong,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '« On naît poète, on devient orateur. »',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text('— Cicéron', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
