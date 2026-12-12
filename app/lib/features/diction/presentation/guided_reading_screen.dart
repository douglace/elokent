import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/local_providers.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../data/diction_audio.dart';
import '../data/diction_providers.dart';
import '../domain/tongue_twister.dart';
import 'diction_screen.dart';
import 'take_screen.dart';

/// Lecture guidée d'une phrase difficile : les syllabes s'allument une à une
/// au tempo choisi.
class GuidedReadingScreen extends ConsumerStatefulWidget {
  const GuidedReadingScreen({super.key, required this.slug});

  final String slug;

  @override
  ConsumerState<GuidedReadingScreen> createState() =>
      _GuidedReadingScreenState();
}

class _GuidedReadingScreenState extends ConsumerState<GuidedReadingScreen>
    with WidgetsBindingObserver {
  DictionAudio? _audio;
  int _step = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _running) _stop();
  }

  void _release() {
    _timer?.cancel();
    _timer = null;
    final audio = _audio;
    _audio = null;
    if (audio != null) unawaited(audio.close());
  }

  Future<void> _speak(TongueTwister twister, {required bool practice}) async {
    final audio = ref.read(dictionAudioProvider)();
    setState(() => _audio = audio);
    try {
      await audio.play(
        twister,
        ref.read(guidedSpeedProvider),
        (index) {
          if (_audio == audio && index != _current) {
            setState(() => _current = index);
          }
        },
        () {
          if (_audio != audio) return;
          _stop();
          setState(() => _step = practice ? 3 : 2);
          if (practice) unawaited(markTwisterWorked(ref, twister));
        },
      );
    } catch (_) {
      if (!mounted || _audio != audio) return;
      _stop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.dictionAudioError),
        ),
      );
    }
  }

  Timer? _timer;

  /// Indice de la syllabe allumée ; -1 quand le rythme est à l'arrêt.
  int _current = -1;

  bool get _running => _timer != null || _audio != null;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _release();
    super.dispose();
  }

  void _stop() {
    _release();
    setState(() {
      _current = -1;
    });
  }

  void _start(TongueTwister twister) {
    final step = ref.read(guidedSpeedProvider).step;
    setState(() {
      _current = 0;
      _timer = Timer.periodic(step, (_) {
        if (_current + 1 < twister.segments.length) {
          setState(() => _current++);
          return;
        }
        _stop();
        setState(() => _step = 3);
        markTwisterWorked(ref, twister);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final twisters = ref.watch(tongueTwistersProvider).valueOrNull ?? const [];
    final twister = twisters
        .where((item) => item.slug == widget.slug)
        .firstOrNull;
    if (twister == null) {
      return Scaffold(
        appBar: AppBar(),
        body: ref.watch(tongueTwistersProvider).isLoading
            ? const Center(child: CircularProgressIndicator())
            : EmptyState(
                icon: Icons.search_off_rounded,
                title: l10n.speechesNotFound,
              ),
      );
    }
    final sameLevel = twisters
        .where((item) => item.level == twister.level)
        .toList();
    final index = sameLevel.indexOf(twister);
    final worked =
        ref.watch(workedSlugsProvider).valueOrNull?.contains(twister.slug) ??
        false;
    final preferences = ref.watch(preferencesProvider).valueOrNull;
    final voice = preferences?.dictionVoice ?? false;
    final ink = theme.brightness == Brightness.light
        ? palette.brandStrong
        : palette.brand;
    final speed = ref.watch(guidedSpeedProvider);

    final takes = ref.watch(takesProvider).valueOrNull ?? [];
    final last = takes.where((t) => t.slug == twister.slug).firstOrNull;
    Future<void> studio({bool replay = false}) async {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              TakeScreen(phrase: twister, take: replay ? last : null),
        ),
      );
      if (mounted) setState(() => _step = 1);
    }

    void open(int target) {
      _stop();
      if (target == sameLevel.length) {
        context.pop();
      } else {
        context.pushReplacement('/diction/${sameLevel[target].slug}');
      }
    }

    const readingWidth = 600.0;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          twisterPosition(l10n, twister, sameLevel),
          style: theme.textTheme.titleMedium,
        ),
        actions: [
          if (worked)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: palette.success,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.dictionWorked,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.success,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.background,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: readingWidth),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: ink),
                        onPressed: index > 0 ? () => open(index - 1) : null,
                        icon: const Icon(Icons.chevron_left_rounded),
                        label: Text(l10n.dictionPrevious),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElokentPrimaryButton(
                        expand: true,
                        label: index < sameLevel.length - 1
                            ? l10n.dictionNext
                            : l10n.dictionFinish,
                        trailingIcon: Icons.chevron_right_rounded,
                        onPressed: () => open(index + 1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: readingWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: palette.accent.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.dictionSound(twister.focus),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: palette.text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Semantics(
                label: twister.text,
                excludeSemantics: true,
                child: _SyllableText(twister: twister, current: _current),
              ),
              const SizedBox(height: 24),
              Semantics(
                liveRegion: true,
                child: Text(switch (_step) {
                  2 => '2 · Imite Élo à ton rythme',
                  3 => '3 · À toi de t’enregistrer',
                  _ => '1 · Écoute la prononciation',
                }, style: theme.textTheme.titleMedium?.copyWith(color: ink)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: ink),
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(l10n.dictionExample),
                onPressed: _running
                    ? null
                    : () => _speak(twister, practice: false),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.dictionVoice),
                value: voice,
                onChanged: preferences == null || _running
                    ? null
                    : (value) => updatePreferences(
                        ref,
                        preferences.copyWith(dictionVoice: value),
                      ),
              ),
              Center(
                child: SegmentedPill<GuidedSpeed>(
                  semanticLabel: l10n.dictionSpeedLabel,
                  selected: speed,
                  onSelected: (value) {
                    if (_running) _stop();
                    ref.read(guidedSpeedProvider.notifier).state = value;
                  },
                  options: [
                    (GuidedSpeed.slow, l10n.dictionSpeedSlow),
                    (GuidedSpeed.normal, l10n.dictionSpeedNormal),
                    (GuidedSpeed.fast, l10n.dictionSpeedFast),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              ElokentPrimaryButton(
                expand: true,
                icon: _running ? Icons.stop_rounded : Icons.play_arrow_rounded,
                label: _running
                    ? l10n.dictionStop
                    : voice
                    ? l10n.dictionTogether
                    : l10n.dictionStart,
                onPressed: _running
                    ? _stop
                    : voice
                    ? () => _speak(twister, practice: true)
                    : () => _start(twister),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: ink),
                    onPressed: _running ? null : () => studio(),
                    icon: const Icon(Icons.mic_none_rounded),
                    label: const Text('S’enregistrer'),
                  ),
                  if (last != null)
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(foregroundColor: ink),
                      onPressed: _running ? null : () => studio(replay: true),
                      icon: const Icon(Icons.headphones_rounded),
                      label: const Text('Se réécouter'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              ElokentSurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      size: 20,
                      color: palette.brand,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        twister.tip,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// La phrase en très grand : les syllabes d'un mot restent ensemble, séparées
/// par un point médian discret.
class _SyllableText extends StatelessWidget {
  const _SyllableText({required this.twister, required this.current});

  final TongueTwister twister;
  final int current;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    final style = TextStyle(
      fontFamily: ElokentTheme.displayFontFamily,
      fontWeight: FontWeight.w600,
      fontSize: 34,
      height: 1.25,
    );
    final idle = current < 0;

    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: [
        for (final word in twister.words)
          Text.rich(
            TextSpan(
              style: style,
              children: [
                for (final (position, segment) in word.indexed) ...[
                  if (position > 0)
                    TextSpan(
                      text: '·',
                      style: TextStyle(
                        color: palette.textSecondary.withValues(alpha: 0.5),
                      ),
                    ),
                  TextSpan(
                    text: twister.segments[segment],
                    style: TextStyle(
                      color: idle || segment < current
                          ? palette.text
                          : segment == current
                          ? (Theme.of(context).brightness == Brightness.light
                                ? palette.brandStrong
                                : palette.brand)
                          : palette.textSecondary,
                      backgroundColor: segment == current
                          ? palette.brandSoft
                          : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
