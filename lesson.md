# Leçons

## 2026-12-09 — Émulateur Android qui rend la machine lente

**Symptôme** : machine très lente au lancement de l'app Flutter sur l'émulateur ; boot émulateur 135 s, puis installation de l'APK en échec (`Failure calling service package: Broken pipe`, `Can't find service: package`).

**Cause** :
1. AVD sur image Android 37 Play Store (16 Ko) avec 2 Go de RAM → swap dans l'invité.
2. Quickboot : la RAM de l'émulateur est adossée à un fichier dans `snapshots/` et écrite en continu sur le disque (~400 Mo/s mesurés), sur un SSD SATA sans DRAM rempli à 88 % → iowait hôte à 45 %, `system_server` tué par le watchdog Android.
3. `hw.ramSize=4096M` (avec suffixe) ignoré : l'émulateur retombe à 2 Go.

**Fix** : nouvel AVD `Elokent_API35` (Android 35 Google APIs, `hw.ramSize = 4096`, GPU host), `fastboot.forceColdBoot = yes`, lancement avec `-no-snapshot`, suppression des anciens AVD et de l'image 37. Résultat : boot 26 s, app prête en 20 s, hot reload 151 ms.

**Leçon** : sur un disque lent ou plein, désactiver le quickboot de l'émulateur ; vérifier la RAM réelle de l'invité (`adb shell cat /proc/meminfo`) plutôt que de se fier à `config.ini` ; identifier qui écrit sur le disque via `/proc/<pid>/io` quand l'iowait grimpe.

**Contexte** : Ubuntu 24.04, Ryzen 5 5500, 31 Go, SSD Lexar NS100, emulator 36.5.10, Flutter 3.41.6 (snap).

## 2026-12-09 — Docker Desktop bloqué sur « starting »

**Symptôme** : `Docker Desktop is unable to start`, état `starting` indéfiniment après le démarrage du PC.

**Cause** : `/media/vex6/work` est dans les dossiers partagés de Docker Desktop, mais cette partition NTFS est montée par udisks à l'ouverture de session, une fraction de seconde après le démarrage du moteur → `engine linux/qemu failed to start: missing shared directory`.

**Fix** : `systemctl --user restart docker-desktop` une fois la partition montée ; correctif durable : monter la partition via `/etc/fstab` (ou la retirer des dossiers partagés).

**Leçon** : chercher `[E]` / `engines]` dans `~/.docker/desktop/log/host/com.docker.backend.log` ; un dossier partagé non monté au démarrage suffit à bloquer le moteur.

**Contexte** : Docker Desktop Linux (VM qemu 6 CPU / 8 Go).

## 2026-12-11 — Le scratchpad peut disparaître en cours de session

**Symptôme** : au moment d'intégrer les discours dans la maquette, le dossier de travail temporaire (`/tmp/.../scratchpad/`) était vide : source de la maquette, résultats bruts de recherche et scripts d'assemblage avaient disparu.
**Cause** : le scratchpad vit dans `/tmp` ; il est vidé au redémarrage de la machine ou par un nettoyage.
**Fix** : maquette récupérée depuis l'artéfact publié (`read_file` sur l'artéfact, puis copie locale) ; données déjà écrites dans le dépôt (`content/`, `docs/content/`), donc rien de perdu côté contenu.
**Leçon** : tout ce qui doit survivre (données assemblées, registre de sources) va dans le dépôt dès qu'il est produit ; le scratchpad ne sert qu'aux brouillons. Pour une maquette publiée, l'artéfact lui-même est la copie de référence.
**Contexte** : catalogue « Grands orateurs » (66 discours, 51 orateurs) et maquette MVP lecture + diction.

## 2026-12-11 — `rootBundle` ne rend jamais les gros fichiers dans un test de widget

**Symptôme** : après le branchement du catalogue, 9 tests de widgets échouaient sur `pumpAndSettle timed out`, l'écran restant sur l'indicateur de chargement.
**Cause** : dans `testWidgets`, l'horloge est simulée. `rootBundle.loadString` décode les fichiers de plus de 50 Ko dans un isolat, dont le résultat n'arrive jamais sous horloge simulée.
**Fix** : les tests remplacent `catalogProvider` par un catalogue préchargé hors horloge simulée (`tester.runAsync` + lecture directe sur disque, voir `app/test/support/memory_store.dart`).
**Leçon** : tout provider qui lit un gros asset doit pouvoir être remplacé dans les tests ; charger la donnée avec `tester.runAsync`, jamais pendant `pumpAndSettle`.
**Contexte** : app Flutter, catalogue de discours (`assets/content/`).

## 2026-12-11 — Feuille modale cachée sous la barre de navigation flottante

**Symptôme** : le bouton « Voir N discours » de la feuille de filtres était recouvert par la barre d'onglets ; le toucher changeait d'onglet.
**Cause** : `showModalBottomSheet` utilise le navigateur le plus proche, ici celui de l'onglet (`StatefulShellRoute`), qui est dessiné sous la barre du shell.
**Fix** : `useRootNavigator: true` dans `showFilterSheet`.
**Leçon** : dans un écran d'onglet, toute feuille ou boîte de dialogue plein écran s'ouvre sur le navigateur racine. C'est un test de widget (toucher réel du bouton) qui l'a révélé, pas l'analyse.
**Contexte** : app Flutter, go_router, `lib/features/speeches/presentation/filter_sheet.dart`.

## 2026-12-12 — Une animation « réduite » qui se termine instantanément

**Symptôme** : avec les animations réduites, l'écran de préparation d'Élo (prévu pour durer 0,9 s) disparaissait dès la première image ; le test ne le trouvait jamais.

**Cause** : par défaut (`AnimationBehavior.normal`), un `AnimationController` divise lui-même sa durée par 20 quand `disableAnimations` est actif. Régler en plus une durée courte à la main ne sert à rien : elle est encore écourtée.

**Fix** : `AnimationController(animationBehavior: AnimationBehavior.preserve)` dans `speech_prep_screen.dart`, et gestion explicite du mode réduit (durée de 900 ms, Élo immobile).

**Leçon** : quand une animation porte une information à lire (messages, progression), choisir `preserve` et décider soi-même de la version réduite. Laisser `normal` pour les animations purement décoratives.

**Contexte** : lot 3, animation avant le prompteur.

## 2026-12-12 — La barre flottante débordait sur écran étroit en grand texte

**Symptôme** : `A RenderFlex overflowed by 29 pixels` dans `elokent_floating_nav.dart` à 320 px de large avec un texte agrandi à 130 %.

**Cause** : la pilule de navigation a une largeur intrinsèque (icônes + libellé de l'onglet actif) sans aucune limite ; rien ne la faisait rétrécir.

**Fix** : la pilule est enveloppée dans `Flexible` + `FittedBox(fit: BoxFit.scaleDown)`.

**Leçon** : tout élément flottant de largeur intrinsèque doit avoir un comportement prévu quand la place manque. Garder un test « 320 px + grand texte » qui traverse l'app jusqu'à l'écran principal, pas seulement l'onboarding.

**Contexte** : lot 3 ; le défaut datait du lot 1 et a été révélé par le nouveau test d'onboarding.

## 2026-12-12 — La CI échouait à l'analyse avec une version de Flutter plus récente qu'en local

**Symptôme** : `flutter analyze` propre en local (Flutter 3.41.6) mais en échec sur GitHub Actions avec 30 avertissements « `package:flutter/material.dart` is deprecated » ; les tests n'étaient même pas lancés. `main` échouait déjà de la même façon.

**Cause** : le workflow installait « la dernière stable » (3.50.3), qui déprécie les imports Material/Cupertino au profit de `material_ui` / `cupertino_ui`. `flutter analyze` sort en erreur dès qu'il y a une remarque, même de niveau info.

**Fix** : `flutter-version: 3.41.6` dans `.github/workflows/ci.yml`, identique à la version locale.

**Leçon** : toujours figer la version de Flutter en CI sur celle utilisée en local, et la monter volontairement. La migration vers `material_ui` reste à faire avant de passer à Flutter 3.47+.

**Contexte** : PR douglace/elokent#1.
