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
