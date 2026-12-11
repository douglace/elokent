# Format des contenus éditoriaux & Balises d'éloquence

Tous les contenus publics d'Elokent (discours, citations, astuces, exercices) sont versionnés dans le dossier [`content/`](../content/) par code de langue ISO 639-1 (ex. `content/fr/`).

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
| `category` | `enum` | Oui | `"inspiration"` \| `"plaidoyer"` \| `"storytelling"` \| `"classique"` \| `"professionnel"` \| `"esprit"` |
| `content` | `string` | Oui | Texte du discours avec balises d'éloquence optionnelles |
| `focus_skills` | `string[]` | Oui | 1 à 4 compétences travaillées (ex. `["Silences", "Anaphore"]`) |
| `license` | `string` | Oui | `"Public Domain"` ou `"CC BY-SA 4.0"` |
| `recommended_wpm` | `int` | Non | Vitesse de départ du prompteur (80 – 200). À défaut : 110 / 125 / 140 / 155 MPM selon le niveau |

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
