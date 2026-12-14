# Elokent
La charte officielle dans docs/CHARTE_GRAPHIQUE.md et ElokentTheme définissent les valeurs claires et sombres. Fredoka pour le texte à prononcer, Nunito pour les commandes. Réutiliser les composants Material et ElokentPrimaryButton. Conserver les espacements de la lecture guidée et la largeur maximale de 600 dp. Pour le texte actif, utiliser brandStrong en clair et brand en sombre sur brandSoft. Le texte en attente garde textSecondary.

## Diction avec Élo
L'exemple audio précède le réglage de la voix pour que l'écoute reste indépendante de la pratique. Le bouton principal reste réservé à la lecture ou à son arrêt. Texte et navigation partagent une largeur maximale de 600 dp pour limiter le trajet du regard. Utiliser le jeton lightBrandStrong pour le fond des boutons primaires portant un texte blanc en mode sombre également, car darkBrandStrong ne donne que 4,44:1. Conserver le libellé accessible une seule fois.

## Atelier de diction
Réutiliser les espacements de la lecture avec les jetons gap (12 dp), inset (20 dp), measure (600 dp) et le style titleLarge pour le texte à enregistrer. Les commandes suivent le thème Material. La barre de niveau utilise la progression Material et un libellé en clair. Le décompte est annoncé en texte avec le contraste du thème et une région dynamique accessible. Conserver une commande d’annulation accessible pendant toute la prise.

La réécoute garde la phrase visible au-dessus des commandes. Les actions individuelles restent groupées dans un Wrap pour éviter de tronquer leurs libellés. La suppression demande confirmation et reste séparée du bouton de comparaison.

## Téléprompteur et bibliothèque audio

Le téléprompteur, ses réglages et le bilan suivent la luminosité de l’application. Utiliser readingBrand pour le ton et les pauses, avec brandStrong en clair et brand en sombre. Pour les indications de souffle, de silence et les mots accentués, readingInk rapproche la teinte du texte de 48 % en clair et 15 % en sombre. Le contraste du texte principal sur le fond atteint 13,74 en clair et 15,68 en sombre. Les repères actifs dépassent 4,5 sur leurs fonds teintés.

Masquer ensemble le titre, le lien et le carrousel des orateurs quand la liste est vide. Sur une fiche sonorisée, le bouton secondaire « Écouter et répéter » ouvre le lecteur. Réserver le bouton principal de la fiche au téléprompteur. Dans le lecteur, employer les espacements gap et inset de la lecture guidée, les contrôles Material et la couleur readingBrand pour la phrase active. Distinguer la source et la disponibilité locale par du texte.
