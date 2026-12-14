/// Gabarit prêt à remplir pour aider l'utilisateur à structurer son propre discours.
class SpeechTemplate {
  const SpeechTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.durationHint,
    required this.defaultTitle,
    required this.content,
  });

  final String id;
  final String title;
  final String subtitle;
  final String durationHint;
  final String defaultTitle;
  final String content;
}

/// Cinq architectures éprouvées pour ne jamais partir d'une page blanche.
const curatedSpeechTemplates = <SpeechTemplate>[
  SpeechTemplate(
    id: 'pitch-60s',
    title: 'Pitch en 60 secondes',
    subtitle: 'Accroche · Problème · Solution · Preuve · Appel',
    durationHint: '~1 min',
    defaultTitle: 'Mon pitch en 60 secondes',
    content: '''> [Ton : énergique, clair et posé]

[respire] Combien de fois avez-vous déjà vécu cette situation : [pause] (décris le problème concret en une phrase) ? [silence]

[respire] Aujourd’hui, trop de personnes perdent du temps parce que (explique la cause principale). [pause] C’est pour répondre à cela que j’ai conçu **(nom du projet ou de l’idée)**.

[respire] Concrètement, cela change **trois choses** : [pause] d’abord (bénéfice 1), [pause] ensuite (bénéfice 2), [pause] et enfin (bénéfice 3). [silence]

> [Ton : confiant et ouvert]

[respire] Si vous voulez en voir un exemple concret dès aujourd’hui, [pause] parlons-en juste après. [silence]''',
  ),
  SpeechTemplate(
    id: 'soutenance',
    title: 'Soutenance ou exposé',
    subtitle: 'Enjeu · Méthode · 3 résultats · Limite · Conclusion',
    durationHint: '~2 min 30',
    defaultTitle: 'Ma soutenance',
    content: '''> [Ton : calme, structuré et légitime]

[respire] Bonjour à toutes et à tous. [pause] Merci de m’accueillir aujourd’hui pour présenter mon travail sur **(sujet de la soutenance)**. [silence]

[respire] Mon point de départ était une question simple : [pause] (formule la problématique en une phrase claire) ?

[respire] Pour y répondre, j’ai avancé en **trois étapes** : [pause] observer (contexte), [pause] tester (méthode), [pause] puis mesurer l’impact réel.

> [Ton : analytique et assuré]

[respire] Ce travail fait ressortir **trois enseignements majeurs**. [pause] Premièrement, (résultat 1). [pause] Deuxièmement, (résultat 2). [pause] Troisièmement, (résultat 3). [silence]

[respire] Bien sûr, cette approche comporte une limite importante : [pause] (nomme honnêtement la limite et comment tu la dépasses).

> [Ton : posé et tourné vers l’avenir]

[respire] En conclusion, ce qu’il faut retenir tient en une idée : [pause] **(ta phrase de synthèse)**. [silence] Je suis prêt à répondre à vos questions.''',
  ),
  SpeechTemplate(
    id: 'reunion',
    title: 'Proposition en réunion',
    subtitle: 'Constat partagé · Proposition · Objection · Décision',
    durationHint: '~1 min 30',
    defaultTitle: 'Ma proposition en réunion',
    content: '''> [Ton : collaboratif et direct]

[respire] Merci de prendre deux minutes sur ce sujet. [pause] Nous sommes tous d’accord sur un constat : [pause] (résume la situation actuelle sans blâmer). [silence]

[respire] Voici ce que je vous propose concrètement : [pause] **(ta proposition en une phrase simple)**.

[respire] Cela nous apporte **deux bénéfices immédiats** : [pause] (gain 1) et (gain 2). [pause] Vous vous demandez peut-être ce que cela demande comme effort : [pause] (réponds calmement à l’objection principale). [silence]

> [Ton : clair et décisif]

[respire] Je propose qu’on valide ce test dès **(date / étape)**, [pause] puis qu’on fasse un point ensemble dans deux semaines. Qu’en pensez-vous ? [silence]''',
  ),
  SpeechTemplate(
    id: 'ceremonie',
    title: 'Toast ou discours de cérémonie',
    subtitle: 'Sourire · Souvenir vécu · 3 qualités · Vœu final',
    durationHint: '~2 min',
    defaultTitle: 'Mon discours de cérémonie',
    content: '''> [Ton : chaleureux, intime et souriant]

[respire] Bonsoir à toutes et à tous. [pause] Je suis très heureux de prendre la parole ce soir pour célébrer **(prénom ou événement)**. [silence]

[respire] Quand je pense à toi, il y a un souvenir qui me revient immédiatement. [pause] C’était (raconte une scène précise, courte et vivante, en 3 phrases). [silence]

[respire] Cette scène résume ce que nous aimons tous chez toi : [pause] ta **(qualité 1)**, [pause] ta **(qualité 2)**, [pause] et surtout ta **(qualité 3)**.

> [Ton : lumineux et ému]

[respire] Alors ce soir, je lève mon verre à (vœu sincère pour la suite). [pause] Merci pour tout ce que tu apportes autour de toi. [silence]''',
  ),
  SpeechTemplate(
    id: 'plaidoyer',
    title: 'Plaidoyer structuré (5 temps)',
    subtitle: 'Exorde · Narration · Confirmation · Réfutation · Péroraison',
    durationHint: '~3 min',
    defaultTitle: 'Mon plaidoyer',
    content: '''> [Ton : posé, grave et habité]

[respire] Il y a des sujets sur lesquels le silence devient un choix. [pause] Aujourd’hui, je veux vous parler de **(ton thème)**. [silence]

[respire] Imaginez un instant : [pause] (raconte une situation concrète qui rend le sujet palpable).

[respire] Ce n’est pas une fatalité. [pause] **Nous pouvons** (action 1). [pause] **Nous pouvons** (action 2). [pause] **Nous pouvons** (action 3). [silence]

> [Ton : nuancé puis crescendo]

[respire] On nous dira peut-être que (objection la plus fréquente). [pause] C’est une crainte compréhensible. [pause] Pourtant, (ta réponse calme et précise). [silence]

[respire] L’histoire ne récompense pas ceux qui attendent des certitudes parfaites. [pause] Elle appartient à ceux qui choisissent d’agir **maintenant**. [silence]''',
  ),
];

SpeechTemplate? templateById(String? id) {
  if (id == null) return null;
  for (final item in curatedSpeechTemplates) {
    if (item.id == id) return item;
  }
  return null;
}
