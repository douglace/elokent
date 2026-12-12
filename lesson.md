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
