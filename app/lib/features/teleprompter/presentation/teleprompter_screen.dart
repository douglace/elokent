import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/eloquence_markup_parser.dart';

/// Aperçu fonctionnel du téléprompteur (socle Phase 0, enrichi en Phase 1).
class TeleprompterScreen extends StatefulWidget {
  const TeleprompterScreen({
    super.key,
    required this.title,
    required this.author,
    required this.content,
  });

  final String title;
  final String author;
  final String content;

  @override
  State<TeleprompterScreen> createState() => _TeleprompterScreenState();
}

class _TeleprompterScreenState extends State<TeleprompterScreen>
    with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late final Ticker _ticker;
  late final List<EloquenceBlock> _blocks;

  bool _isPlaying = false;
  bool _showMarkers = true;
  bool _useSerif = true;
  int _wpm = 135;
  double _fontSize = 28;
  Duration? _lastTick;

  @override
  void initState() {
    super.initState();
    _blocks = EloquenceMarkupParser.parse(widget.content);
    _ticker = createTicker(_onTick);
  }

  void _onTick(Duration elapsed) {
    if (!_isPlaying || !_scrollController.hasClients) return;
    final previous = _lastTick;
    _lastTick = elapsed;
    if (previous == null) return;

    final dtSeconds = (elapsed - previous).inMicroseconds / 1e6;
    // Vitesse verticale calibrée proportionnellement au réglage MPM et à la taille du texte.
    final pixelsPerSecond = (_wpm / 135.0) * (_fontSize * 1.45);
    final maxScroll = _scrollController.position.maxScrollExtent;
    final nextOffset = (_scrollController.offset + pixelsPerSecond * dtSeconds)
        .clamp(0.0, maxScroll);

    _scrollController.jumpTo(nextOffset);
    if (nextOffset >= maxScroll) {
      _togglePlay(forcePlay: false);
    }
  }

  void _togglePlay({bool? forcePlay}) {
    final nextState = forcePlay ?? !_isPlaying;
    setState(() {
      _isPlaying = nextState;
      _lastTick = null;
    });
    if (nextState) {
      if (!_ticker.isActive) _ticker.start();
      WakelockPlus.enable().ignore();
    } else {
      if (_ticker.isActive) _ticker.stop();
      WakelockPlus.disable().ignore();
    }
  }

  void _reset() {
    _togglePlay(forcePlay: false);
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scrollController.dispose();
    WakelockPlus.disable().ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final baseTextStyle = (_useSerif
            ? GoogleFonts.newsreader()
            : GoogleFonts.plusJakartaSans())
        .copyWith(
      fontSize: _fontSize,
      height: 1.55,
      color: colorScheme.onSurface,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: Theme.of(context).textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.author,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.teleprompterMarkers,
            onPressed: () => setState(() => _showMarkers = !_showMarkers),
            icon: Icon(
              _showMarkers ? Icons.visibility : Icons.visibility_off_outlined,
              color: _showMarkers ? colorScheme.secondary : null,
            ),
          ),
          IconButton(
            tooltip: 'Serif / Sans',
            onPressed: () => setState(() => _useSerif = !_useSerif),
            icon: const Icon(Icons.font_download_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Zone de focus visuelle dans le tiers supérieur
          Positioned(
            top: MediaQuery.sizeOf(context).height * 0.20,
            left: 16,
            right: 16,
            child: IgnorePointer(
              child: Container(
                height: _fontSize * 2.4,
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    horizontal: BorderSide(
                      color: colorScheme.primary.withValues(alpha: 0.22),
                    ),
                  ),
                ),
              ),
            ),
          ),
          GestureDetector(
            onTap: _togglePlay,
            child: ListView(
              controller: _scrollController,
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.sizeOf(context).height * 0.22,
                24,
                MediaQuery.sizeOf(context).height * 0.55,
              ),
              children: _blocks
                  .map(
                    (block) => _buildBlock(
                      context,
                      block,
                      baseTextStyle,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(
              top: BorderSide(color: colorScheme.outline),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Text(
                    l10n.teleprompterWpmLabel(_wpm),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                        ),
                  ),
                  Expanded(
                    child: Slider(
                      value: _wpm.toDouble(),
                      min: 80,
                      max: 200,
                      divisions: 24,
                      onChanged: (value) =>
                          setState(() => _wpm = value.round()),
                    ),
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => _fontSize = (_fontSize - 2).clamp(20, 40),
                    ),
                    icon: const Icon(Icons.text_decrease),
                  ),
                  IconButton(
                    onPressed: () => setState(
                      () => _fontSize = (_fontSize + 2).clamp(20, 40),
                    ),
                    icon: const Icon(Icons.text_increase),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.replay),
                    label: Text(l10n.teleprompterReset),
                  ),
                  const SizedBox(width: 16),
                  FilledButton.icon(
                    onPressed: _togglePlay,
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    label: Text(
                      _isPlaying
                          ? l10n.teleprompterPause
                          : l10n.teleprompterPlay,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlock(
    BuildContext context,
    EloquenceBlock block,
    TextStyle baseTextStyle,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    if (block is ToneNoteBlock) {
      if (!_showMarkers) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 16, top: 8),
        child: Text(
          'Ton : ${block.note}',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.secondary,
                fontStyle: FontStyle.italic,
                letterSpacing: 0.3,
              ),
        ),
      );
    }

    final paragraph = block as ParagraphBlock;
    final spans = <InlineSpan>[];

    for (final token in paragraph.tokens) {
      switch (token.type) {
        case EloquenceTokenType.text:
          spans.add(TextSpan(text: token.text));
        case EloquenceTokenType.emphasis:
          spans.add(
            TextSpan(
              text: token.text,
              style: _showMarkers
                  ? TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    )
                  : null,
            ),
          );
        case EloquenceTokenType.pause:
          if (_showMarkers) {
            spans.add(_markerSpan(' · pause ', colorScheme.secondary));
          }
        case EloquenceTokenType.silence:
          if (_showMarkers) {
            spans.add(_markerSpan(' — silence ', colorScheme.secondary));
          }
        case EloquenceTokenType.breath:
          if (_showMarkers) {
            spans.add(_markerSpan(' ○ respire ', ElokentColors.darkAccentBreath));
          }
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: RichText(
        text: TextSpan(style: baseTextStyle, children: spans),
      ),
    );
  }

  InlineSpan _markerSpan(String label, Color color) {
    return WidgetSpan(
      alignment: PlaceholderAlignment.middle,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: color.withValues(alpha: 0.35)),
        ),
        child: Text(
          label.trim(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ),
    );
  }
}
