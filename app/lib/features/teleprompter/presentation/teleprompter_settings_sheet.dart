import 'package:flutter/material.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/eloquence_markup_parser.dart';

/// État immuable des réglages de la scène téléprompteur.
@immutable
class TeleprompterSettings {
  const TeleprompterSettings({
    required this.wpm,
    required this.fontSize,
    required this.aidLevel,
    required this.useSerif,
    required this.narrowMargins,
    required this.countdown,
    required this.mirrorMode,
    required this.hapticCues,
  });

  final int wpm;
  final double fontSize;
  final PromptAidLevel aidLevel;
  final bool useSerif;
  final bool narrowMargins;
  final bool countdown;
  final bool mirrorMode;
  final bool hapticCues;

  TeleprompterSettings copyWith({
    int? wpm,
    double? fontSize,
    PromptAidLevel? aidLevel,
    bool? useSerif,
    bool? narrowMargins,
    bool? countdown,
    bool? mirrorMode,
    bool? hapticCues,
  }) => TeleprompterSettings(
    wpm: wpm ?? this.wpm,
    fontSize: fontSize ?? this.fontSize,
    aidLevel: aidLevel ?? this.aidLevel,
    useSerif: useSerif ?? this.useSerif,
    narrowMargins: narrowMargins ?? this.narrowMargins,
    countdown: countdown ?? this.countdown,
    mirrorMode: mirrorMode ?? this.mirrorMode,
    hapticCues: hapticCues ?? this.hapticCues,
  );
}

/// Feuille modale sombre regroupant tous les réglages hors scène du prompteur.
class TeleprompterSettingsSheet extends StatefulWidget {
  const TeleprompterSettingsSheet({
    super.key,
    required this.initial,
    required this.recommendedWpm,
    required this.onChanged,
  });

  final TeleprompterSettings initial;
  final int recommendedWpm;
  final ValueChanged<TeleprompterSettings> onChanged;

  @override
  State<TeleprompterSettingsSheet> createState() =>
      _TeleprompterSettingsSheetState();
}

class _TeleprompterSettingsSheetState extends State<TeleprompterSettingsSheet> {
  static const _wpmPresets = [110, 125, 140, 155];

  late TeleprompterSettings _settings = widget.initial;

  void _update(TeleprompterSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;

    final aidDescription = switch (_settings.aidLevel) {
      PromptAidLevel.guided => l10n.teleprompterAidGuidedDesc,
      PromptAidLevel.minimal => l10n.teleprompterAidMinimalDesc,
      PromptAidLevel.stage => l10n.teleprompterAidStageDesc,
      PromptAidLevel.keywords =>
        'Ne garde que les débuts de phrases et mots forts pour mémoriser (appui long pour révéler)',
    };

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.teleprompterSettingsTitle,
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).closeButtonTooltip,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: palette.border.withValues(alpha: 0.6)),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [

              // 1. Rythme de lecture
              _SectionTitle(l10n.teleprompterSpeedSection),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    l10n.teleprompterWpmLabel(_settings.wpm),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: palette.brand,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (_settings.wpm == widget.recommendedWpm) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: palette.brandSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.teleprompterRecommended,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.brand,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (_settings.wpm != widget.recommendedWpm)
                    TextButton(
                      onPressed: () => _update(
                        _settings.copyWith(wpm: widget.recommendedWpm),
                      ),
                      child: Text(
                        '${widget.recommendedWpm} (${l10n.teleprompterRecommended.toLowerCase()})',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: palette.brand,
                        ),
                      ),
                    ),
                ],
              ),
              Slider(
                value: _settings.wpm.toDouble(),
                min: 80,
                max: 200,
                divisions: 24,
                onChanged: (value) =>
                    _update(_settings.copyWith(wpm: value.round())),
              ),
              Row(
                children: [
                  for (final preset in _wpmPresets)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: preset == _wpmPresets.last ? 0 : 8,
                        ),
                        child: _ChoicePill(
                          label: '$preset',
                          selected: _settings.wpm == preset,
                          onTap: () => _update(_settings.copyWith(wpm: preset)),
                        ),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 22),

              // 2. Accompagnement pédagogique
              _SectionTitle(l10n.teleprompterAidSection),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final (level, label) in [
                    (PromptAidLevel.guided, l10n.teleprompterAidGuided),
                    (PromptAidLevel.minimal, l10n.teleprompterAidMinimal),
                  ])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: level == PromptAidLevel.minimal ? 0 : 8,
                        ),
                        child: _ChoicePill(
                          label: label,
                          selected: _settings.aidLevel == level,
                          onTap: () =>
                              _update(_settings.copyWith(aidLevel: level)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final (level, label) in [
                    (PromptAidLevel.stage, l10n.teleprompterAidStage),
                    (PromptAidLevel.keywords, 'Mots-clés'),
                  ])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: level == PromptAidLevel.keywords ? 0 : 8,
                        ),
                        child: _ChoicePill(
                          label: label,
                          selected: _settings.aidLevel == level,
                          onTap: () =>
                              _update(_settings.copyWith(aidLevel: level)),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                aidDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),

              const SizedBox(height: 22),

              // 3. Confort visuel
              _SectionTitle(l10n.teleprompterTypographySection),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    l10n.teleprompterFontSize,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Réduire la taille',
                    onPressed: _settings.fontSize <= 20
                        ? null
                        : () => _update(
                            _settings.copyWith(
                              fontSize: (_settings.fontSize - 2).clamp(20, 48),
                            ),
                          ),
                    icon: const Icon(Icons.text_decrease_rounded),
                  ),
                  Text(
                    '${_settings.fontSize.round()} pt',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: palette.brand,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Augmenter la taille',
                    onPressed: _settings.fontSize >= 48
                        ? null
                        : () => _update(
                            _settings.copyWith(
                              fontSize: (_settings.fontSize + 2).clamp(20, 48),
                            ),
                          ),
                    icon: const Icon(Icons.text_increase_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: _ChoicePill(
                      label: l10n.teleprompterFontNunito,
                      selected: !_settings.useSerif,
                      onTap: () => _update(_settings.copyWith(useSerif: false)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ChoicePill(
                      label: l10n.teleprompterFontSerif,
                      selected: _settings.useSerif,
                      onTap: () => _update(_settings.copyWith(useSerif: true)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.teleprompterMargins),
                subtitle: Text(
                  l10n.teleprompterMarginsBody,
                  style: theme.textTheme.bodySmall,
                ),
                value: _settings.narrowMargins,
                onChanged: (value) =>
                    _update(_settings.copyWith(narrowMargins: value)),
              ),

              const SizedBox(height: 14),

              // 4. Options de scène
              _SectionTitle(l10n.teleprompterStageSection),
              const SizedBox(height: 4),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.teleprompterCountdown),
                subtitle: Text(
                  l10n.teleprompterCountdownBody,
                  style: theme.textTheme.bodySmall,
                ),
                value: _settings.countdown,
                onChanged: (value) =>
                    _update(_settings.copyWith(countdown: value)),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.teleprompterMirror),
                subtitle: Text(
                  l10n.teleprompterMirrorBody,
                  style: theme.textTheme.bodySmall,
                ),
                value: _settings.mirrorMode,
                onChanged: (value) =>
                    _update(_settings.copyWith(mirrorMode: value)),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.teleprompterHaptics),
                subtitle: Text(
                  l10n.teleprompterHapticsBody,
                  style: theme.textTheme.bodySmall,
                ),
                value: _settings.hapticCues,
                onChanged: (value) =>
                    _update(_settings.copyWith(hapticCues: value)),
              ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        color: palette.textSecondary,
        letterSpacing: 0.9,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Material(
      color: selected ? palette.brandSoft : palette.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? palette.brand : palette.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: selected ? palette.brand : palette.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
