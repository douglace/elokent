import 'package:flutter/material.dart';

import '../../../core/config/supabase_config.dart';
import '../../../l10n/generated/app_localizations.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                SupabaseConfig.isConfigured
                    ? Icons.cloud_done_outlined
                    : Icons.offline_bolt_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(
                SupabaseConfig.isConfigured
                    ? 'Supabase connecté'
                    : 'Mode démonstration local',
              ),
              subtitle: Text(
                SupabaseConfig.isConfigured
                    ? 'Synchronisation et authentification actives.'
                    : 'Configurez SUPABASE_URL et SUPABASE_ANON_KEY pour activer les comptes.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
