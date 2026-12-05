import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';

class CultureScreen extends StatelessWidget {
  const CultureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.cultureTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.cultureQuotes),
              Tab(text: l10n.cultureTips),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            Center(child: Text('Catalogue de citations & mode Déclamer (Phase 2)')),
            Center(child: Text('Fiches d\'astuces reliées aux discours (Phase 2)')),
          ],
        ),
      ),
    );
  }
}
