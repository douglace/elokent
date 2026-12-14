# Audio des discours

Les 30 entrées marquées `audio: true` dans `content/fr/speeches.json` forment la sélection de lancement. Ce marqueur sert à préparer les pistes. Un déploiement sans URL audio conserve la lecture du texte et masque les commandes audio. Les textes manga actuels sont des créations originales.

## Préparer les pistes

Garder les sources et les réponses de synthèse hors du répertoire public. Pour chaque discours, le nom du dossier correspond au slug du catalogue. La commande suivante assemble les pistes existantes sans consommation de crédits. Elle signale les pistes manquantes et renvoie un code non nul si le lot est incomplet.

```sh
python3 scripts/content/speech_audio.py --sources ../sources-privees --out ../audio
```

Pour inclure une voix originale, placer dans le dossier des sources les fichiers `<slug>.mp3` et `<slug>.json`. Le JSON doit documenter `source`, `license` et `redistribution` (booléen vrai uniquement si la diffusion publique et le téléchargement ont été vérifiés). Pour une prise fidèle, ajouter `text` (empreinte SHA-256 du champ content encodé en UTF-8) et `times` (paires début et fin en millisecondes, une par phrase). Sans ces repères vérifiés, l’archive est réservée à l’écoute et une narration est nécessaire pour répéter. Contrôler les obligations de crédit de chaque archive avant publication.

Pour une synthèse payante, fournir la variable d’environnement ELEVENLABS_API_KEY uniquement sur la machine de production audio. Choisir une voix autorisée à la redistribution. La commande ci-dessous facture un discours et conserve la réponse de l’[API de synthèse avec repères](https://elevenlabs.io/docs/api-reference/text-to-speech/convert-with-timestamps) pour les exécutions suivantes. Le tarif de cette API peut différer du tarif du connecteur. Omettre --slug traite toute la sélection.

```sh
python3 scripts/content/speech_audio.py --sources ../sources-privees --out ../audio \
  --slug manga-banc --generate "$VOICE_ID"
```

Vérifier les phrases, accents, noms propres et coupes par écoute. Un changement de texte invalide les anciens repères. Ne publier que les fichiers nécessaires du répertoire de sortie après contrôle.

## Diffusion

Servir les dossiers par HTTPS sans authentification. Le serveur doit répondre aux requêtes Range pour le déplacement dans le MP3 et autoriser l’origine de l’application web pour les requêtes CORS. Chaque index référence les pistes par leur empreinte SHA-256. Mettre les MP3 en ligne avant les index.

```sh
cd app
flutter run --dart-define=ELOKENT_AUDIO_URL=https://exemple.org/audio/
```

Sur le web, si les pistes se trouvent sous `audio/` à côté de l’application, activer `--dart-define=ELOKENT_WEB_AUDIO=true`. Le téléchargement local utilise le répertoire de support de l’application sur mobile et Cache Storage dans le navigateur. Les deux modes partagent le fichier quand l’original correspond au texte.

## Recette

1. Ouvrir une fiche audio. Lancer puis suspendre l’écoute, passer en répétition et vérifier que la première phrase seule est lue.
2. Vérifier la réécoute, la phrase suivante et la précédente. En automatique, vérifier une pause de même durée que la phrase et l’arrêt à la dernière phrase.
3. Télécharger les deux modes, fermer le lecteur, couper le réseau et le rouvrir. Vérifier aussi un discours à deux pistes. Retirer le téléchargement.
4. Simuler une interruption du téléchargement. Le lot incomplet ne doit pas être annoncé comme disponible. Le texte doit rester lisible.
