# Format des contenus éditoriaux & Balises d'éloquence

Tous les contenus publics d'Elokent (discours, citations, astuces, exercices) sont versionnés dans le dossier [`content/`](../content/) par code de langue ISO 639-1 (ex. `content/fr/`).

Le référentiel des orateurs, commun à toutes les langues, est dans [`content/orators.json`](../content/orators.json). Seul `content/fr/` doit fournir tous les fichiers ; une autre langue (ex. `content/en/` pour les discours en VO) peut ne contenir que `speeches.json`.

Cela permet à la communauté de proposer de nouveaux contenus par simple **Pull Request** sur GitHub.

---

## 1. Syntaxe des balises d'éloquence (Téléprompteur)

Le téléprompteur d'Elokent interprète un mini-langage volontairement simple et lisible même en texte brut. L'utilisateur peut activer ou masquer ces repères visuels à tout moment.

| Syntaxe dans le texte | Rendu au téléprompteur | Effet pédagogique |
| :--- | :--- | :--- |
| `[pause]` | Puce discrète bleu brume `· pause` | Pause courte (~0,8 à 1 s) pour laisser respirer une idée |
| `[silence]` | Repère allongé bleu brume `— silence` | Silence appuyé (~2 s) pour créer du poids dramatique ou rhétorique |
| `[respire]` | Icône/badge léger `○ respire` | Inspiration calme et abdominale avant une longue phrase |
| `**mot ou groupe**` | Texte mis en valeur en **Or théâtre (`#D4A853`)** et semi-gras | Mot clé à accentuer par la voix ou l'intonation |
| `> [Ton : ...]` | Bandeau d'intention en italique au début d'un paragraphe | Indication d'énergie ou de nuance (ex. `> [Ton : calme et posé]`) |

### Exemple complet

```markdown
> [Ton : calme, regard posé]

On croit souvent que l'éloquence consiste à parler **vite** [pause] et à remplir chaque seconde. [silence]
[respire] En réalité, c'est tout l'**inverse**.
```

---

> **Copie embarquée dans l'app** : Flutter ne lit que `app/assets/content/`. Après toute modification de `content/orators.json` ou d'un `speeches.json`, lancer `python3 scripts/content/sync_app_assets.py`. La CI échoue si la copie est périmée.

## 2. Structure des fichiers `content/<lang>/`

### 2.1 Discours — `content/fr/speeches.json`
Un tableau JSON d'objets respectant les champs suivants :

| Champ | Type | Obligatoire | Description |
| :--- | :--- | :---: | :--- |
| `slug` | `string` | Oui | Identifiant unique URL-safe (ex. `le-pouvoir-du-silence`) |
| `language` | `string` | Oui | Code langue (`"fr"`) |
| `title` | `string` | Oui | Titre du discours |
| `author` | `string` | Oui | Auteur ou `"Elokent (Original)"` |
| `context` | `string` | Oui | Contexte historique ou objectif pédagogique (1 à 3 phrases) |
| `level` | `enum` | Oui | `"beginner"` \| `"intermediate"` \| `"advanced"` \| `"expert"` |
| `category` | `enum` | Oui | `"inspiration"` \| `"plaidoyer"` \| `"storytelling"` \| `"classique"` \| `"professionnel"` \| `"esprit"` \| `"ia"` |
| `content` | `string` | Oui | Texte du discours avec balises d'éloquence optionnelles |
| `focus_skills` | `string[]` | Oui | 1 à 4 compétences travaillées (ex. `["Silences", "Anaphore"]`) |
| `license` | `string` | Oui | `"Public Domain"` ou `"CC BY-SA 4.0"` |
| `recommended_wpm` | `int` | Non | Vitesse de départ du prompteur (80 – 200). À défaut : 110 / 125 / 140 / 155 MPM selon le niveau |
| `title_fr` | `string` | Non | Traduction française du titre (discours en VO) |
| `orator` | `string` | Non* | Slug d'un orateur de `content/orators.json` |
| `date` | `string` | Non | Date du discours : `AAAA`, `AAAA-MM` ou `AAAA-MM-JJ`. L'époque affichée se calcule à partir d'elle |
| `place` | `string` | Non | Lieu et assemblée (ex. `"Paris, Assemblée nationale législative"`) |
| `themes` | `string[]` | Non | 1 à 3 thèmes parmi : `liberté`, `justice`, `paix`, `égalité`, `éducation`, `indépendance`, `courage`, `démocratie`, `droits des femmes`, `abolition`, `science et progrès`, `humanité`, `écologie`, `leadership`, `travail et vocation`, `numérique et IA`, `résilience`, `liens et société` |
| `license_basis` | `string` | Non* | Pourquoi le texte est libre (ex. `"Auteur mort en 1885"`) |
| `source_label` | `string` | Non | Nom de la source (ex. `"Wikisource"`) |
| `source_url` | `string` | Non* | Page d'où le texte a été copié |
| `full_text_url` | `string` | Non | Texte intégral (lien « Texte intégral ») |
| `excerpt` | `bool` | Non | `true` si le contenu est un extrait du discours |

\* Obligatoires quand `license` vaut `"Public Domain"`.

#### Règle des discours du domaine public
- **Auteur mort avant le 1er janvier 1956** (70 ans en France en 2026), sans prorogation de guerre active. Pour une œuvre d'un pays hors UE, la durée du pays d'origine s'applique si elle est plus courte : `license_basis` doit alors contenir « durée la plus courte » (le validateur refuse sinon tout orateur mort après 1955).
- **Transcription réutilisable** (Wikisource, Avalon Project, publication officielle). Pas de Gallica (réutilisation commerciale sous licence BnF), ni d'édition moderne annotée.
- **Texte de l'orateur intact** : coupures marquées `[…]`, didascalies d'époque retirées. Les balises de lecture ajoutées relèvent d'Elokent (CC BY-SA 4.0).
- **Longueur conseillée de l'extrait** (avertissement du validateur) : Débutant 60 – 130 mots, Intermédiaire 130 – 250, Avancé 250 – 450, Expert 450 – 700 (ou langue ancienne).
- Chaque ajout est consigné dans le [registre des grands orateurs](content/recherche-grands-orateurs.md).

### 2.1 bis Orateurs — `content/orators.json`

| Champ | Type | Obligatoire | Description |
| :--- | :--- | :---: | :--- |
| `slug` | `string` | Oui | Identifiant unique (ex. `victor-hugo`) |
| `name` | `string` | Oui | Nom d'usage |
| `born` / `died` | `int` | Oui / Non | Années de naissance et de mort |
| `country` | `string` | Oui | Pays (en français) |
| `region` | `enum` | Oui | `"Europe"` \| `"Afrique"` \| `"Amériques"` \| `"Asie"` \| `"Océanie"` |
| `role` | `enum` | Oui | `"chef d'État"` \| `"parlementaire"` \| `"militant"` \| `"penseur ou scientifique"` \| `"chef militaire ou religieux"` |
| `bio` | `string` | Oui | Deux phrases rédigées par Elokent (CC BY-SA 4.0) |

Pas de portrait au MVP (droits des images) : l'app affiche un monogramme.

> Les champs `word_count` et `estimated_seconds` sont calculés automatiquement à l'import (hors balises) sur la base de la vitesse conseillée.

### 2.2 Phrases difficiles — `content/fr/tongue_twisters.json` (MVP)
Un tableau JSON d'objets. Les virelangues de `exercises.json` (`type: "tongue_twister"`) migrent ici.

| Champ | Type | Obligatoire | Description |
| :--- | :--- | :---: | :--- |
| `slug` | `string` | Oui | Identifiant unique |
| `language` | `string` | Oui | Code langue (`"fr"`) |
| `level` | `enum` | Oui | `"beginner"` \| `"intermediate"` \| `"advanced"` \| `"expert"` |
| `text` | `string` | Oui | La phrase telle qu'elle s'écrit |
| `segments` | `string[]` | Oui | Découpage pour la lecture guidée (syllabes ou groupes), dans l'ordre ; leur concaténation avec espaces redonne `text` à la ponctuation près |
| `focus` | `string` | Oui | Son travaillé (ex. `"S / CH"`, `"R"`, `"T / K"`) |
| `tip` | `string` | Oui | Astuce de prononciation (1 à 2 phrases) |
| `source` | `string` | Non | Origine (ex. `"Traditionnel"`) |

```json
{
  "slug": "chaussettes-archiduchesse",
  "language": "fr",
  "level": "beginner",
  "text": "Les chaussettes de l'archiduchesse sont-elles sèches, archi-sèches ?",
  "segments": ["Les", "chau", "ssettes", "de", "l'ar", "chi", "du", "chesse", "sont", "-elles", "sè", "ches,", "ar", "chi", "-sè", "ches ?"],
  "focus": "S / CH",
  "tip": "Commence lentement en exagérant l'ouverture des lèvres, puis accélère au troisième tour.",
  "source": "Traditionnel"
}
```

> **Post-MVP** : les citations (2.3), les astuces (2.4) et les exercices (2.5) restent versionnés mais ne sont pas affichés dans l'application au lancement (voir [MVP.md](MVP.md)).

### 2.3 Citations — `content/fr/quotes.json` (post-MVP)
| Champ | Type | Obligatoire | Description |
| :--- | :--- | :---: | :--- |
| `slug` | `string` | Oui | Identifiant unique |
| `language` | `string` | Oui | Code langue (`"fr"`) |
| `text` | `string` | Oui | Texte exact de la citation |
| `author` | `string` | Oui | Auteur |
| `theme` | `string` | Oui | Ex. `"Parole & Silence"`, `"Courage"`, `"Persévérance"`, `"Sagesse"`, `"Leadership"` |
| `default_tone` | `string` | Oui | Intention conseillée pour le mode *Déclamer* (ex. `"Solennel"`, `"Chaleureux"`, `"Convaincant"`) |

### 2.4 Astuces — `content/fr/tips.json` (post-MVP)
| Champ | Type | Obligatoire | Description |
| :--- | :--- | :---: | :--- |
| `slug` | `string` | Oui | Identifiant unique |
| `language` | `string` | Oui | Code langue (`"fr"`) |
| `title` | `string` | Oui | Titre court et clair |
| `pillar` | `enum` | Oui | `"voix_souffle"` \| `"diction"` \| `"rythme_silences"` \| `"rhetorique"` \| `"posture_trac"` |
| `summary` | `string` | Oui | L'essentiel en 1 à 2 phrases |
| `body_markdown` | `string` | Oui | Contenu structuré (erreur fréquente, bon réflexe, exemple) |
| `read_minutes` | `int` | Oui | Temps de lecture estimé (1 à 5) |
| `related_speech_slugs` | `string[]` | Non | Liste de `slug` de discours pour pratiquer immédiatement |

### 2.5 Exercices — `content/fr/exercises.json` (post-MVP)
| Champ | Type | Obligatoire | Description |
| :--- | :--- | :---: | :--- |
| `slug` | `string` | Oui | Identifiant unique |
| `language` | `string` | Oui | Code langue (`"fr"`) |
| `type` | `enum` | Oui | `"tongue_twister"` \| `"breathing"` \| `"improvisation"` |
| `title` | `string` | Oui | Nom de l'exercice |
| `difficulty` | `enum` | Oui | `"beginner"` \| `"intermediate"` \| `"advanced"` |
| `prompt_content` | `string` | Oui | Texte du virelangue, consigne de respiration ou sujet d'improvisation |
| `config` | `object` | Oui | Paramètres spécifiques (`repetitions`, `inhale/hold/exhale`, `prep_seconds/speak_seconds`, etc.) |

---

## 3. Règles de droits d'auteur

- **Strictement autorisés** :
  - Discours et citations du **domaine public** (en France/UE : auteur décédé depuis plus de 70 ans).
  - Créations **100 % originales** soumises par les contributeurs sous licence **CC BY-SA 4.0**.
- **Interdits** :
  - Extraits de discours contemporains, livres, films ou conférences encore protégés par le droit d'auteur sans autorisation explicite écrite compatible CC BY-SA 4.0.

---

## 4. Validation automatique

Avant d'ouvrir une Pull Request, exécutez le script de validation :

```bash
python3 scripts/content/validate_content.py
```
