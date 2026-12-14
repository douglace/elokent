import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';
import '../../teleprompter/presentation/eloquence_text.dart';
import '../data/studio_providers.dart';
import '../domain/auto_annotator.dart';
import '../domain/speech_templates.dart';

/// Éditeur du Studio personnel : rédaction, barre d'insertion des balises
/// d'éloquence, auto-annotation locale, aperçu et lancement direct au prompteur.
class StudioEditorScreen extends ConsumerStatefulWidget {
  const StudioEditorScreen({super.key, this.speechId, this.templateId});

  final String? speechId;
  final String? templateId;

  @override
  ConsumerState<StudioEditorScreen> createState() => _StudioEditorScreenState();
}

class _StudioEditorScreenState extends ConsumerState<StudioEditorScreen> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  late String _id;
  bool _loaded = false;
  bool _preview = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _id = widget.speechId ?? 'user-${DateTime.now().millisecondsSinceEpoch}';
    if (widget.speechId == null) {
      final template = templateById(widget.templateId);
      if (template != null) {
        _titleController.text = template.defaultTitle;
        _contentController.text = template.content;
      }
      _loaded = true;
    }
    _contentController.addListener(_onTextChanged);
    _titleController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _titleController
      ..removeListener(_onTextChanged)
      ..dispose();
    _contentController
      ..removeListener(_onTextChanged)
      ..dispose();
    super.dispose();
  }

  void _loadExistingIfNeeded(List<UserSpeech> speeches) {
    if (_loaded || widget.speechId == null) return;
    final found = speeches.where((s) => s.id == widget.speechId).firstOrNull;
    if (found != null) {
      _titleController.text = found.title;
      _contentController.text = found.content;
    }
    _loaded = true;
  }

  void _insertToken(String token, {String? wrapSuffix}) {
    final text = _contentController.text;
    final sel = _contentController.selection;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;

    String replacement;
    int cursorOffset;
    if (wrapSuffix != null) {
      final selected = start < end ? text.substring(start, end) : 'mot clé';
      replacement = '$token$selected$wrapSuffix';
      cursorOffset = start + replacement.length;
    } else {
      replacement = token;
      cursorOffset = start + replacement.length;
    }

    final updated = text.replaceRange(start, end, replacement);
    _contentController.value = TextEditingValue(
      text: updated,
      selection: TextSelection.collapsed(offset: cursorOffset),
    );
  }

  void _applyAutoAnnotate() {
    final before = _contentController.text;
    if (before.trim().isEmpty) return;
    final annotated = autoAnnotateSpeech(before);
    if (annotated == before) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ton texte possède déjà des repères.')),
      );
      return;
    }
    _contentController.text = annotated;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Repères de souffle et de pauses ajoutés.'),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () => _contentController.text = before,
        ),
      ),
    );
  }

  Future<void> _pasteFromClipboard() async {
    final messenger = ScaffoldMessenger.of(context);
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final pasted = data?.text?.trim();
    if (pasted == null || pasted.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Le presse-papiers ne contient aucun texte.')),
      );
      return;
    }
    if (_contentController.text.trim().isEmpty) {
      _contentController.text = pasted;
    } else {
      _contentController.text = '${_contentController.text.trim()}\n\n$pasted';
    }
    messenger.showSnackBar(
      const SnackBar(content: Text('Texte importé depuis le presse-papiers.')),
    );
  }

  Future<UserSpeech?> _persist() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Écris ou colle d’abord le texte de ton discours.'),
        ),
      );
      return null;
    }
    final title = _titleController.text.trim().isEmpty
        ? 'Discours sans titre'
        : _titleController.text.trim();
    final speech = UserSpeech(
      id: _id,
      title: title,
      content: content,
      updatedAt: DateTime.now(),
    );
    setState(() => _saving = true);
    try {
      await saveUserSpeech(ref, speech);
      return speech;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveAndClose() async {
    final saved = await _persist();
    if (saved != null && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _saveAndPractice() async {
    final saved = await _persist();
    if (saved != null && mounted) {
      context.push('/studio/${saved.id}/teleprompter');
    }
  }

  String _formatDuration(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    if (m == 0) return '$s s';
    return '$m min ${s.toString().padLeft(2, '0')} s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final speeches = ref.watch(userSpeechesProvider).valueOrNull;
    if (speeches != null) _loadExistingIfNeeded(speeches);

    final words = EloquenceMarkupParser.countSpokenWords(
      _contentController.text,
    );
    final durationSec = EloquenceMarkupParser.estimateDurationSeconds(
      _contentController.text,
      wpm: 125,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.speechId == null ? 'Nouveau discours' : 'Modifier'),
        actions: [
          TextButton(
            onPressed: _saving ? null : _saveAndClose,
            child: const Text('Enregistrer'),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: palette.background,
            border: Border(top: BorderSide(color: palette.border)),
          ),
          child: Align(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: ElokentPrimaryButton(
                expand: true,
                icon: Icons.play_arrow_rounded,
                label: 'Répéter au prompteur',
                onPressed: _saving ? null : _saveAndPractice,
              ),
            ),
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              TextField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                style: theme.textTheme.titleLarge,
                decoration: InputDecoration(
                  hintText: 'Titre du discours (ex. Soutenance, Pitch…)',
                  filled: true,
                  fillColor: palette.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: palette.border),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '$words mots · ~${_formatDuration(durationSec)} à 125 MPM',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: palette.brand,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  ChoiceChip(
                    label: Text(_preview ? 'Écrire' : 'Aperçu'),
                    selected: _preview,
                    onSelected: (v) => setState(() => _preview = v),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (!_preview) ...[
                // Barre d'insertion rapide de balises d'éloquence + auto-annotateur
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _MarkupChip(
                        label: '+ Respire',
                        onTap: () => _insertToken('[respire] '),
                      ),
                      const SizedBox(width: 6),
                      _MarkupChip(
                        label: '+ Pause',
                        onTap: () => _insertToken(' [pause] '),
                      ),
                      const SizedBox(width: 6),
                      _MarkupChip(
                        label: '+ Silence',
                        onTap: () => _insertToken(' [silence] '),
                      ),
                      const SizedBox(width: 6),
                      _MarkupChip(
                        label: '+ Emphase',
                        onTap: () => _insertToken('**', wrapSuffix: '**'),
                      ),
                      const SizedBox(width: 6),
                      _MarkupChip(
                        label: '+ Ton',
                        onTap: () => _insertToken('\n> [Ton : calme et posé]\n\n'),
                      ),
                      const SizedBox(width: 6),
                      _MarkupChip(
                        label: 'Auto-annoter',
                        highlight: true,
                        onTap: _applyAutoAnnotate,
                      ),
                      const SizedBox(width: 6),
                      _MarkupChip(
                        label: 'Coller',
                        onTap: _pasteFromClipboard,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _contentController,
                  minLines: 12,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                  decoration: InputDecoration(
                    hintText:
                        'Écris ou colle ton discours ici.\n\nAstuce : touche « Auto-annoter » pour ajouter automatiquement des repères [respire], [pause] et [silence].',
                    filled: true,
                    fillColor: palette.surface,
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(color: palette.border),
                    ),
                  ),
                ),
              ] else ...[
                ElokentSurfaceCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: _contentController.text.trim().isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(
                            'Écris quelques lignes pour voir l’aperçu annoté.',
                            style: theme.textTheme.bodySmall,
                          ),
                        )
                      : EloquenceText(
                          blocks: EloquenceMarkupParser.parse(
                            _contentController.text,
                          ),
                          paragraphSpacing: 16,
                          style: theme.textTheme.bodyLarge!.copyWith(
                            height: 1.65,
                          ),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkupChip extends StatelessWidget {
  const _MarkupChip({
    required this.label,
    required this.onTap,
    this.highlight = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final palette = context.elokentColors;
    return Material(
      color: highlight ? palette.brandSoft : palette.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: highlight ? palette.brand : palette.border,
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: highlight ? palette.brand : palette.text,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
