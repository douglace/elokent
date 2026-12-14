import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/domain/models.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../core/widgets/elokent_button.dart';
import '../../../core/widgets/elokent_surface_card.dart';
import '../../speeches/presentation/speech_widgets.dart';
import '../../teleprompter/domain/eloquence_markup_parser.dart';
import '../data/studio_providers.dart';
import '../domain/speech_templates.dart';

/// Studio personnel : liste des discours créés par l'utilisateur, accès aux
/// gabarits, import par collage et lancement direct au téléprompteur.
class StudioListScreen extends ConsumerWidget {
  const StudioListScreen({super.key});

  Future<void> _showTemplatesSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final palette = sheetContext.elokentColors;
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.82,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'Choisir un gabarit',
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: MaterialLocalizations.of(
                        sheetContext,
                      ).closeButtonTooltip,
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Chaque modèle est déjà structuré et annoté : remplace simplement les passages entre parenthèses.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                for (final template in curatedSpeechTemplates) ...[
                  ElokentSurfaceCard(
                    padding: const EdgeInsets.all(14),
                    borderRadius: 16,
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push('/studio/new?template=${template.id}');
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: palette.brandSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.article_outlined,
                            size: 20,
                            color: palette.brand,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${template.title} · ${template.durationHint}',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                template.subtitle,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: palette.textSecondary,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    UserSpeech speech,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce discours ?'),
        content: Text(
          '« ${speech.title} » sera supprimé de cet appareil. Cette action est définitive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: ctx.elokentColors.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await deleteUserSpeech(ref, speech.id);
    }
  }

  Future<void> _duplicate(WidgetRef ref, UserSpeech speech) async {
    final now = DateTime.now();
    await saveUserSpeech(
      ref,
      UserSpeech(
        id: 'user-${now.millisecondsSinceEpoch}',
        title: '${speech.title} (copie)',
        content: speech.content,
        updatedAt: now,
      ),
    );
  }

  Future<void> _exportSpeech(BuildContext context, UserSpeech speech) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: '# ${speech.title}\n\n${speech.content}'),
    );
    messenger.showSnackBar(
      const SnackBar(content: Text('Discours copié dans le presse-papiers')),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final speechesAsync = ref.watch(userSpeechesProvider);
    final counts =
        ref.watch(studioPracticeCountsProvider).valueOrNull ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Studio · Mes discours'),
        actions: [
          IconButton(
            tooltip: 'Partir d’un gabarit',
            onPressed: () => _showTemplatesSheet(context),
            icon: const Icon(Icons.auto_stories_outlined),
          ),
        ],
      ),
      bottomNavigationBar: BottomAction(
        label: 'Nouveau discours',
        icon: Icons.add_rounded,
        onPressed: () => context.push('/studio/new'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: speechesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const EmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Impossible de charger tes discours',
            ),
            data: (speeches) {
              if (speeches.isEmpty) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    ElokentSurfaceCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Icon(
                            Icons.edit_note_rounded,
                            size: 40,
                            color: palette.brand,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Prépare tes vrais discours',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Oral, soutenance, pitch, réunion ou mariage : écris ou colle ton texte, ajoute tes repères de souffle et répète-le au prompteur 100 % hors ligne.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: palette.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElokentPrimaryButton(
                            expand: true,
                            icon: Icons.auto_stories_outlined,
                            label: 'Partir d’un gabarit guidé',
                            onPressed: () => _showTemplatesSheet(context),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showTemplatesSheet(context),
                    icon: const Icon(Icons.auto_stories_outlined, size: 18),
                    label: const Text('Créer depuis un gabarit (pitch, oral, toast…)'),
                  ),
                  const SizedBox(height: 14),
                  for (final speech in speeches) ...[
                    _UserSpeechCard(
                      speech: speech,
                      practiceCount: counts[speech.id] ?? 0,
                      onEdit: () => context.push('/studio/${speech.id}'),
                      onRead: () =>
                          context.push('/studio/${speech.id}/teleprompter'),
                      onDuplicate: () => _duplicate(ref, speech),
                      onExport: () => _exportSpeech(context, speech),
                      onDelete: () => _confirmDelete(context, ref, speech),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _UserSpeechCard extends StatelessWidget {
  const _UserSpeechCard({
    required this.speech,
    required this.practiceCount,
    required this.onEdit,
    required this.onRead,
    required this.onDuplicate,
    required this.onExport,
    required this.onDelete,
  });

  final UserSpeech speech;
  final int practiceCount;
  final VoidCallback onEdit;
  final VoidCallback onRead;
  final VoidCallback onDuplicate;
  final VoidCallback onExport;
  final VoidCallback onDelete;

  String _formatDuration(int sec) {
    if (sec < 60) return '~$sec s';
    final min = (sec / 60).round();
    return '~$min min';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.elokentColors;
    final words = EloquenceMarkupParser.countSpokenWords(speech.content);
    final duration = EloquenceMarkupParser.estimateDurationSeconds(
      speech.content,
      wpm: 125,
    );

    return ElokentSurfaceCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 18,
      onTap: onEdit,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  speech.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Actions',
                onSelected: (action) {
                  switch (action) {
                    case 'edit':
                      onEdit();
                    case 'duplicate':
                      onDuplicate();
                    case 'export':
                      onExport();
                    case 'delete':
                      onDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Modifier')),
                  PopupMenuItem(value: 'duplicate', child: Text('Dupliquer')),
                  PopupMenuItem(value: 'export', child: Text('Copier le texte')),
                  PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                '$words mots · ${_formatDuration(duration)}',
                style: theme.textTheme.bodySmall,
              ),
              if (practiceCount > 0)
                Text(
                  '· Répété $practiceCount fois',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: palette.brand,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              Text(
                '· ${DateFormat('dd/MM/yyyy').format(speech.updatedAt)}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Éditer'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElokentPrimaryButton(
                  expand: true,
                  icon: Icons.play_arrow_rounded,
                  label: 'Répéter',
                  onPressed: onRead,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
