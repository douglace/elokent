# Elokent — règles de travail

## Développement mobile (Flutter)

- **Toujours travailler en `flutter run` + hot reload** (`r`) / hot restart (`R`) sur l'émulateur `Elokent_API35`.
  - Lancer l'émulateur : `~/Android/Sdk/emulator/emulator -avd Elokent_API35 -no-snapshot`
  - Puis depuis `app/` : `flutter run`
- **Ne jamais lancer `flutter build` (apk, appbundle, web, etc.) en local.** Les builds se font uniquement sur GitHub Actions (`.github/workflows/ci.yml`).

## Émulateur `Elokent_API35`

- Image Android 35 « Google APIs » x86_64, sans Play Store, 4 Go de RAM, GPU `host`, 4 cœurs.
- Quickboot désactivé (`fastboot.forceColdBoot = yes`) : sur cette machine, les snapshots quickboot écrivent la RAM de l'émulateur sur le disque en continu (~400 Mo/s), ce qui saturait le SSD et faisait planter Android. Le démarrage à froid prend ~26 s.
- Dans `config.ini`, écrire `hw.ramSize = 4096` **sans suffixe** `M` : avec `4096M`, l'émulateur retombe à 2 Go.
