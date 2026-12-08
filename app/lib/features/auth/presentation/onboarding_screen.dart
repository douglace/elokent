import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/local_database.dart';
import '../../../core/data/local_providers.dart';
import '../../../core/domain/models.dart';
import '../../../core/widgets/elo_mascot.dart';
import '../../../l10n/generated/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  PracticeGoal _goal = PracticeGoal.general;
  Level _level = Level.beginner;
  int _minutes = 5;
  bool _saving = false;
  bool _saveFailed = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await ref
          .read(localStoreProvider)
          .savePreferences(
            Preferences(
              initialLevel: _level,
              dailyMinutes: _minutes,
              goal: _goal,
            ),
          );
      if (mounted) ref.invalidate(preferencesProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saveFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final preferences = ref.watch(preferencesProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: preferences.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    error is LocalDatabaseInUse
                        ? localizations.onboardingStorageInUse
                        : localizations.onboardingStorageError,
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(preferencesProvider),
                    child: Text(localizations.onboardingRetry),
                  ),
                ],
              ),
              data: (_) => ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.all(24),
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: EloMascot(
                      size: 68,
                      expression: EloExpression.encouraging,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    localizations.onboardingTitle,
                    style: textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.onboardingIntro,
                    style: textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<PracticeGoal>(
                    initialValue: _goal,
                    decoration: InputDecoration(
                      labelText: localizations.onboardingGoal,
                    ),
                    isExpanded: true,
                    items: [
                      for (final (goal, label) in [
                        (
                          PracticeGoal.general,
                          localizations.onboardingGoalGeneral,
                        ),
                        (
                          PracticeGoal.confidence,
                          localizations.onboardingGoalConfidence,
                        ),
                        (
                          PracticeGoal.diction,
                          localizations.onboardingGoalDiction,
                        ),
                        (
                          PracticeGoal.speech,
                          localizations.onboardingGoalSpeech,
                        ),
                      ])
                        DropdownMenuItem(value: goal, child: Text(label)),
                    ],
                    onChanged: _saving
                        ? null
                        : (goal) => setState(() => _goal = goal!),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    localizations.onboardingLevel,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (level, label) in [
                        (Level.beginner, localizations.onboardingBeginner),
                        (
                          Level.intermediate,
                          localizations.onboardingIntermediate,
                        ),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: _level == level,
                          onSelected: _saving
                              ? null
                              : (_) => setState(() => _level = level),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    localizations.onboardingDuration,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final minutes in Preferences.dailyOptions)
                        ChoiceChip(
                          label: Text(localizations.onboardingMinutes(minutes)),
                          selected: _minutes == minutes,
                          onSelected: _saving
                              ? null
                              : (_) => setState(() => _minutes = minutes),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  if (_saveFailed)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        localizations.onboardingSaveError,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(localizations.onboardingGuest),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.onboardingLocalNote,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
