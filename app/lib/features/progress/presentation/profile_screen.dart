import 'package:flutter/material.dart';

import '../../../core/config/supabase_config.dart';
import '../../../core/theme/elokent_theme.dart';
import '../../../l10n/generated/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.elokentColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.progressTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: palette.brandSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  SupabaseConfig.isConfigured
                      ? Icons.cloud_done_outlined
                      : Icons.offline_bolt_outlined,
                  color: palette.brandStrong,
                ),
              ),
              title: Text(
                SupabaseConfig.isConfigured
                    ? 'Supabase connecté'
                    : 'Mode invité hors ligne',
              ),
              subtitle: Text(
                SupabaseConfig.isConfigured
                    ? 'Synchronisation et authentification actives.'
                    : 'Configure SUPABASE_URL et SUPABASE_ANON_KEY pour activer la synchronisation facultative.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
